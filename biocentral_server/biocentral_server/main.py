import os

from pathlib import Path
from fastapi import FastAPI
from redis.asyncio import Redis
from importlib.metadata import version
from contextlib import asynccontextmanager
from fastapi.responses import HTMLResponse, JSONResponse
from apscheduler.triggers.cron import CronTrigger
from fastapi.middleware.cors import CORSMiddleware
from apscheduler.schedulers.background import BackgroundScheduler

from .server_management import (
    BodySizeLimitMiddleware,
    UserManager,
    EmbeddingDatabaseFactory,
    PredictionCache,
    UniProtStore,
    FileManager,
    QueueFullError,
    init_rate_limiter,
    rate_limiter as rate_limiter_module,
)

# Import module routers
from .predict import router as predict_router
from .active_learning import router as al_router
from .proteins import router as proteins_router
from .custom_models import router as custom_models_router
from .embeddings import embeddings_router, projection_router
from .biocentral_service import router as biocentral_service_router

from .utils import str2bool, Constants, get_logger
from .biocentral_service import run_deep_health_check

logger = get_logger(__name__)

__version__ = version("biocentral-server")


def _setup_directories():
    required_directories = ["logs", "storage"]
    for directory in required_directories:
        if not os.path.exists(directory):
            os.makedirs(directory)


def _log_cached_hf_models():
    from huggingface_hub import scan_cache_dir
    from huggingface_hub.errors import CacheNotFound
    from huggingface_hub.constants import HF_HUB_CACHE
    from pathlib import Path

    try:
        hf_cache_dir = Path(HF_HUB_CACHE).expanduser().resolve()

        cache_info = scan_cache_dir()

        cached_models = []
        for repo in cache_info.repos:
            if repo.repo_type == "model":
                cached_models.append(repo.repo_id)

        logger.info(f"HF cache directory: {hf_cache_dir}")
        logger.info(f"Locally cached HF models: {cached_models}")
    except CacheNotFound as e:
        logger.error(f"Failed to log cached HF models: {e}")


def cleanup_database_task():
    """Scheduled task to cleanup old embeddings"""
    cleanup_schedule_days = 30
    try:
        logger.info("[SCHEDULED] Running database cleanup...")

        embeddings_db = EmbeddingDatabaseFactory().get_embeddings_db()
        db_stats_prior = embeddings_db.get_database_statistics()
        logger.info(f"[SCHEDULED] Database statistics before cleanup: {db_stats_prior}")

        # Cleanup embeddings older than 30 days
        n_removed_entries = embeddings_db.cleanup_database(older_than_days=cleanup_schedule_days)

        logger.info(
            f"[SCHEDULED] Database cleanup completed. Removed {n_removed_entries} entries."
        )
        db_stats_post = embeddings_db.get_database_statistics()
        logger.info(f"[SCHEDULED] Database statistics after cleanup: {db_stats_post}")

        # Cleanup predictions older than 30 days
        n_removed_predictions = PredictionCache.get_instance().cleanup(older_than_days=cleanup_schedule_days)
        logger.info(
            f"[SCHEDULED] Prediction cache cleanup removed {n_removed_predictions} entries."
        )

    except Exception as e:
        logger.error(f"[SCHEDULED] Error during database cleanup: {e}", exc_info=True)


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application lifespan events"""
    # Startup
    debug = str2bool(str(os.environ.get("SERVER_DEBUG", "True")))

    # Rate Limiting
    redis_host = os.environ.get("REDIS_JOBS_HOST", "redis-jobs")
    redis_port = int(os.environ.get("REDIS_JOBS_PORT", "6379"))
    redis_conn = Redis(host=redis_host, port=redis_port, db=1)
    if not debug:
        await init_rate_limiter(
            redis=redis_conn,
            identifier_func=UserManager.get_user_id_from_request,
            enabled=True,
        )
    else:
        await init_rate_limiter(
            redis=redis_conn,
            identifier_func=UserManager.get_random_user_id,
            enabled=False,
        )

    # Directories
    _setup_directories()

    # Log cached hf models
    _log_cached_hf_models()

    # Verify file management works
    file_manager = FileManager("startup_test")

    logger.info("Running file management verification...")
    if not file_manager.verify_storage_backend():
        raise Exception("File management verification failed!")
    logger.info("File management verification successful!")

    # Verify databases are ready
    embedding_db = EmbeddingDatabaseFactory().get_embeddings_db()
    prediction_cache = PredictionCache.get_instance()
    if embedding_db is None or prediction_cache is None:
        raise Exception("Database initialization failed!")
    uniprot_init, uniprot_error = UniProtStore().verify_initialized()
    if not uniprot_init:
        raise uniprot_error
    logger.info("Database initialization successful!")

    # Scheduled tasks
    # Start background scheduler
    scheduler = BackgroundScheduler()

    # Schedule cleanup task
    scheduler.add_job(
        cleanup_database_task,
        CronTrigger(hour=2, minute=0),  # Daily at 2:00 AM
        id="cleanup_database",
        name="Cleanup old embeddings",
        replace_existing=True,
    )

    scheduler.start()
    logger.info(f"Scheduled jobs: {scheduler.get_jobs()}")
    logger.info("Application startup complete.")

    yield

    # Shutdown
    logger.info("Shutting down application...")
    scheduler.shutdown()
    logger.info("Background scheduler stopped")
    if rate_limiter_module._redis is not None:
        await rate_limiter_module._redis.close()
        logger.info("Redis connection closed in rate limiter")


def create_app() -> FastAPI:
    """Create and configure FastAPI application"""
    app = FastAPI(
        title="Biocentral Server",
        description="API for biocentral services",
        version=__version__,
        lifespan=lifespan,
    )

    # Add middleware
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=[
            "Content-Type",
            "Access-Control-Allow-Headers",
            "Authorization",
            "X-Requested-With",
        ],
    )
    app.add_middleware(BodySizeLimitMiddleware)

    @app.exception_handler(QueueFullError)
    async def queue_full_exception_handler(request, exc):
        return JSONResponse(
            status_code=503,
            content={"detail": str(exc)},
            headers={"Retry-After": "60"},
        )

    # Include module routers
    prefix = "/api/v1"
    app.include_router(biocentral_service_router, prefix=prefix)
    app.include_router(embeddings_router, prefix=prefix)
    app.include_router(projection_router, prefix=prefix)
    app.include_router(al_router, prefix=prefix)
    app.include_router(predict_router, prefix=prefix)
    app.include_router(custom_models_router, prefix=prefix)
    app.include_router(proteins_router, prefix=prefix)

    # Health check
    @app.get("/health")
    async def health_check():
        return {"status": "healthy", "version": __version__}

    # Deep health check
    @app.get("/health/deep")
    async def deep_health_check():
        return await run_deep_health_check()

    # Landing page
    assets_dir = Path(os.environ.get("ASSETS_DIR", "assets/"))
    landing_file_content = None
    landing_file = assets_dir / "landing.html"
    if landing_file.exists():
        with open(landing_file, "r") as landing_file:
            landing_file_content = landing_file.read()

        if landing_file_content is None or len(landing_file_content) == 0:
            raise Exception("Landing page file not found or is empty!")

    @app.get("/", include_in_schema=False)
    async def landing_page():
        return HTMLResponse(content=landing_file_content)

    return app


app = create_app()


def run_server(host: str = "0.0.0.0", port: int = Constants.SERVER_DEFAULT_PORT):
    """Run the server"""
    debug = str2bool(str(os.environ.get("SERVER_DEBUG", "True")))

    import uvicorn

    if debug:
        uvicorn.run(
            "biocentral_server.main:app",
            host=host,
            port=port,
            reload=True,
            reload_dirs=[os.path.dirname(__file__)],
            log_level="info",
        )
    else:
        # For production
        uvicorn.run(app, host=host, port=port, log_level="info")


if __name__ == "__main__":
    run_server()
