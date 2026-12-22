#!/usr/bin/env python3
"""Initialize the server: model repository (ONNX models) and the local Swiss-Prot SQLite database.

This script downloads ONNX models from configured URLs and places them
in the correct directory structure based on explicit folder:url pairs.
Then downloads the biocentral Swiss-Prot database and loads the data into the uniprot_store.
"""

import importlib.util
import os
import sys
import logging
import shlex
import tarfile
from pathlib import Path
from typing import List, Tuple

import httpx
from tqdm import tqdm

# Configure logging
logging.basicConfig(
    level=logging.INFO, format="%(asctime)s - %(name)s - %(levelname)s - %(message)s"
)
logger = logging.getLogger(__name__)

# Model vars
MODEL_REPOSITORY_PATH = Path(os.getenv("MODEL_REPOSITORY_PATH", "/app/models"))

# Uniprot vars
UNIPROT_PATH = Path(os.getenv("UNIPROT_PATH", "/app/uniprot"))
UNIPROT_DOWNLOAD_URL = os.getenv("UNIPROT_DOWNLOAD_URL", "")
UNIPROT_RELEASE_URL = os.getenv("UNIPROT_RELEASE_URL", "")


def is_archive_url(url: str) -> bool:
    """Check if URL points to an archive file.

    Args:
        url: URL to check

    Returns:
        True if URL ends with .tar.gz or .tgz, False otherwise
    """
    return url.endswith(".tar.gz") or url.endswith(".tgz")


def parse_folder_spec(folder_spec: str) -> Tuple[str, str]:
    """Parse folder specification into folder name and version.

    Examples:
        "tmbed/1" -> ("tmbed", "1")
        "tmbed" -> ("tmbed", "1")
        "_internal_esm2_t33_onnx/2" -> ("_internal_esm2_t33_onnx", "2")

    Args:
        folder_spec: Folder specification string

    Returns:
        Tuple of (folder_name, version)
    """
    if "/" in folder_spec:
        folder, version = folder_spec.rsplit("/", 1)
        return folder.strip(), version.strip()
    return folder_spec.strip(), "1"


def extract_archive(archive_path: Path, target_dir: Path) -> bool:
    """Extract tar.gz archive to target directory.

    Args:
        archive_path: Path to the tar.gz archive
        target_dir: Directory to extract to

    Returns:
        True if successful, False otherwise
    """
    try:
        logger.info(f"Extracting {archive_path} to {target_dir}")
        with tarfile.open(archive_path, "r:gz") as tar:
            tar.extractall(path=target_dir)

        # List extracted files for verification
        extracted_files = list(target_dir.rglob("*"))
        logger.info(f"Extracted {len(extracted_files)} files to {target_dir}")
        for file_path in extracted_files:
            if file_path.is_file():
                logger.info(f"  - {file_path.relative_to(target_dir)}")

        return True
    except Exception as e:
        logger.error(f"Failed to extract archive {archive_path}: {e}")
        return False


def download_file(url: str, output_path: Path) -> bool:
    """Download a file from a URL with progress tracking.

    Args:
        url: URL to download from
        output_path: Local path to save the file

    Returns:
        True if successful, False otherwise
    """
    try:
        logger.info(f"Downloading {url} to {output_path}")
        output_path.parent.mkdir(parents=True, exist_ok=True)

        with httpx.stream("GET", url, timeout=300.0) as response:
            response.raise_for_status()

            total_size = int(response.headers.get("content-length", 0))
            if total_size == 0:
                logger.warning(f"No content-length header for {url}")

            with (
                open(output_path, "wb") as f,
                tqdm(
                    desc=output_path.name,
                    total=total_size if total_size > 0 else None,
                    unit="B",
                    unit_scale=True,
                    unit_divisor=1024,
                ) as pbar,
            ):
                for chunk in response.iter_bytes(chunk_size=8192):
                    f.write(chunk)
                    pbar.update(len(chunk))

        logger.info(f"Successfully downloaded {url} to {output_path}")
        return True

    except httpx.TimeoutException:
        logger.error(f"Timeout downloading {url}")
        return False
    except httpx.HTTPStatusError as e:
        logger.error(f"HTTP error downloading {url}: {e.response.status_code}")
        return False
    except Exception as e:
        logger.error(f"Failed to download {url}: {e}")
        return False


def parse_model_downloads() -> List[Tuple[str, str]]:
    """Parse MODEL_DOWNLOADS environment variable.

    Expected format: "folder1:url1 folder2:url2 folder3:url3"

    Returns:
        List of (folder_name, url) tuples
    """
    downloads_str = os.getenv("MODEL_DOWNLOADS", "")

    if not downloads_str:
        logger.error("MODEL_DOWNLOADS environment variable must be set")
        logger.error(
            "Example: MODEL_DOWNLOADS='_internal_esm2_t33_onnx:https://example.com/esm2.onnx prott5_sec:https://example.com/sec.onnx'"
        )
        sys.exit(1)

    # Parse space-separated "folder:url" pairs
    downloads = []
    for pair in shlex.split(downloads_str):
        # Split on the first colon only, allowing URLs to contain colons
        if ":" not in pair:
            logger.error(f"Invalid download pair format: {pair}. Expected 'folder:url'")
            sys.exit(1)

        # Split only on the first colon to handle URLs with colons in path/query
        parts = pair.split(":", 1)
        if len(parts) != 2:
            logger.error(f"Invalid download pair format: {pair}. Expected 'folder:url'")
            sys.exit(1)

        folder, url = parts
        folder = folder.strip()
        url = url.strip()

        # Basic validation that we have a valid folder name and URL
        if not folder or not url:
            logger.error(
                f"Invalid download pair format: {pair}. Both folder and URL must be non-empty"
            )
            sys.exit(1)

        downloads.append((folder, url))

    logger.info(f"Configured downloads: {len(downloads)} pairs")
    for folder, url in downloads:
        logger.info(f"  {folder} -> {url}")

    return downloads


def validate_onnx_file(file_path: Path) -> bool:
    """Validate that a file is a valid ONNX model.

    Args:
        file_path: Path to the ONNX file

    Returns:
        True if valid ONNX file, False otherwise
    """
    if not file_path.exists():
        return False

    # Check file size (should be at least 1KB for a real model)
    if file_path.stat().st_size < 1024:
        logger.warning(
            f"ONNX file {file_path} is too small ({file_path.stat().st_size} bytes)"
        )
        return False

    # Check if it's a valid protobuf file (ONNX files are protobuf)
    try:
        with open(file_path, "rb") as f:
            # Read first few bytes to check for protobuf format
            header = f.read(16)

            # ONNX files are protobuf files, so they should start with protobuf wire format
            # The first byte should be a valid protobuf field tag (0x08, 0x12, etc.)
            if len(header) == 0:
                logger.warning(f"File {file_path} is empty")
                return False

            # Check if it looks like a protobuf file by trying to parse it
            # ONNX files typically start with field 1 (ModelProto) which is tag 0x0A
            first_byte = header[0]
            if first_byte not in [
                0x08,
                0x0A,
                0x12,
                0x1A,
                0x22,
                0x2A,
                0x32,
                0x3A,
                0x42,
                0x4A,
                0x52,
                0x5A,
                0x62,
                0x6A,
                0x72,
                0x7A,
            ]:
                logger.warning(
                    f"File {file_path} does not appear to be a valid protobuf/ONNX file (first byte: 0x{first_byte:02x})"
                )
                return False

    except Exception as e:
        logger.error(f"Error reading file {file_path}: {e}")
        return False

    # Additional validation: try to load with onnx if available
    try:
        import onnx

        model = onnx.load(str(file_path))
        # Basic validation that it's a proper ONNX model
        if not hasattr(model, "graph") or not model.graph:
            logger.warning(f"File {file_path} loaded as ONNX but has no graph")
            return False
        logger.info(f"✓ Validated ONNX file {file_path}")
        return True
    except ImportError:
        # onnx not available, skip this validation
        logger.info(
            f"ONNX library not available, skipping detailed validation for {file_path}"
        )
        return True
    except Exception as e:
        logger.warning(f"File {file_path} failed ONNX validation: {e}")
        return False


def download_model(url: str, output_path: Path) -> bool:
    """Download a model from a URL with progress tracking and validation.

    Args:
        url: URL to download from
        output_path: Local path to save the file

    Returns:
        True if successful, False otherwise
    """
    try:
        logger.info(f"Downloading {url} to {output_path}")
        output_path.parent.mkdir(parents=True, exist_ok=True)

        # Download to temporary file first (atomic write)
        temp_path = output_path.with_suffix(output_path.suffix + ".tmp")

        with httpx.stream("GET", url, timeout=300.0) as response:
            response.raise_for_status()

            # Log response headers for debugging
            logger.debug(f"Response headers for {url}:")
            for key, value in response.headers.items():
                logger.debug(f"  {key}: {value}")

            total_size = int(response.headers.get("content-length", 0))
            if total_size == 0:
                logger.warning(f"No content-length header for {url}")

            bytes_written = 0
            with (
                open(temp_path, "wb") as f,
                tqdm(
                    desc=output_path.name,
                    total=total_size if total_size > 0 else None,
                    unit="B",
                    unit_scale=True,
                    unit_divisor=1024,
                ) as pbar,
            ):
                for chunk in response.iter_bytes(chunk_size=8192):
                    f.write(chunk)
                    bytes_written += len(chunk)
                    pbar.update(len(chunk))

            logger.info(f"Downloaded {bytes_written} bytes to {temp_path}")
            if total_size > 0 and bytes_written != total_size:
                logger.warning(
                    f"Size mismatch: expected {total_size}, got {bytes_written}"
                )

        # Validate the downloaded file
        logger.info(
            f"Validating downloaded file: {temp_path} (size: {temp_path.stat().st_size} bytes)"
        )
        if not validate_onnx_file(temp_path):
            # Log some debug information about the file
            try:
                with open(temp_path, "rb") as f:
                    first_bytes = f.read(32)
                    logger.error(
                        f"File validation failed. First 32 bytes: {first_bytes.hex()}"
                    )
                    logger.error(f"First 32 bytes as text: {first_bytes}")
            except Exception as e:
                logger.error(f"Could not read file for debugging: {e}")
            temp_path.unlink(missing_ok=True)
            return False

        # Atomic move to final location
        temp_path.rename(output_path)
        logger.info(f"Successfully downloaded {url} to {output_path}")
        return True

    except httpx.TimeoutException:
        logger.error(f"Timeout downloading {url}")
        return False
    except httpx.HTTPStatusError as e:
        logger.error(f"HTTP error downloading {url}: {e.response.status_code}")
        return False
    except Exception as e:
        logger.error(f"Failed to download {url}: {e}")
        return False


def download_to_folder(folder_spec: str, url: str) -> bool:
    """Download a model to a specific folder.

    Supports:
    - Single ONNX files: downloads to {folder}/{version}/model.onnx
    - tar.gz archives: extracts to {folder}/{version}/

    Args:
        folder_spec: Folder specification (e.g., "tmbed/1", "prott5_sec")
        url: URL to download from

    Returns:
        True if successful, False otherwise
    """
    folder_name, version = parse_folder_spec(folder_spec)
    target_dir = MODEL_REPOSITORY_PATH / folder_name / version

    if is_archive_url(url):
        # Download and extract archive
        logger.info(f"Processing archive for {folder_spec} from {url}")

        # Check if target directory already has content
        if target_dir.exists() and any(target_dir.iterdir()):
            logger.info(f"Archive already extracted to {target_dir}")
            return True

        # Download archive to temporary location
        archive_path = target_dir / "download.tar.gz"
        target_dir.mkdir(parents=True, exist_ok=True)

        if not download_file(url, archive_path):
            return False

        if not extract_archive(archive_path, target_dir):
            return False

        # Clean up archive
        archive_path.unlink()
        logger.info(f"✓ Successfully extracted archive to {target_dir}")
        return True
    else:
        # Download single ONNX file
        model_path = target_dir / "model.onnx"

        # Check if already exists and is valid
        if model_path.exists() and validate_onnx_file(model_path):
            logger.info(
                f"Model {folder_spec} already exists and is valid at {model_path}"
            )
            return True

        logger.info(f"Downloading single file for {folder_spec} from {url}")
        return download_model(url, model_path)


def _uniprot_store_module():
    """Load the shared storage module copied into the init image by its Dockerfile."""
    candidates = (
        Path(__file__).with_name("uniprot_store.py"),
        Path(__file__).resolve().parents[2]
        / "biocentral_server"
        / "server_management"
        / "databases"
        / "uniprot_store"
        / "uniprot_store.py",
    )
    module_path = next((path for path in candidates if path.is_file()), None)
    if module_path is None:
        raise FileNotFoundError("Could not locate the shared uniprot_store.py module")
    spec = importlib.util.spec_from_file_location("_biocentral_uniprot_store", module_path)
    if spec is None or spec.loader is None:
        raise ImportError(f"Could not load UniProt storage module from {module_path}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def _resolve_release() -> str | None:
    """Return the configured Biocentral UniProt release string, or None on failure.

    If UNIPROT_RELEASE_URL is set, bc_reldate.txt is downloaded from cloud storage and its
    version line (swissprot_<release>_biocentral_<n>, comment lines start with '#') is used.
    Otherwise the UNIPROT_RELEASE environment variable (or 'unknown') is the fallback.
    """
    if not UNIPROT_RELEASE_URL:
        return os.getenv("UNIPROT_RELEASE", "unknown")
    UNIPROT_PATH.mkdir(parents=True, exist_ok=True)
    release_file_name = "bc_reldate.txt"
    release_path = UNIPROT_PATH / release_file_name
    if not download_file(UNIPROT_RELEASE_URL, release_path):
        logger.error("Failed to download UniProt release file from %s", UNIPROT_RELEASE_URL)
        return None
    for line in release_path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            logger.info("Configured UniProt release: %s", line)
            return line
    logger.error("Release file %s does not contain a release string", release_path)
    return None


def init_uniprot() -> int:
    """Initialize UniProt through the shared storage module."""
    release = _resolve_release()
    if release is None:
        return 1
    store = _uniprot_store_module()
    initialized = store.initialize_uniprot_database(
        data_directory=UNIPROT_PATH,
        download_url=UNIPROT_DOWNLOAD_URL,
        release=release,
        force_rebuild=os.getenv("UNIPROT_FORCE_REBUILD") == "1",
    )
    return 0 if initialized else 1


def init_models() -> int:
    """Initialize the model repository.

    Returns:
        Exit code (0 for success, 1 for failure)
    """
    logger.info("Starting model repository initialization...")
    logger.info(f"Model repository path: {MODEL_REPOSITORY_PATH}")

    # Parse environment variables
    downloads = parse_model_downloads()

    # Download each model
    successful_downloads = []
    failed_downloads = []

    for folder_spec, url in downloads:
        if download_to_folder(folder_spec, url):
            successful_downloads.append(folder_spec)
            logger.info(f"✓ Successfully processed {folder_spec}")
        else:
            failed_downloads.append(folder_spec)
            logger.error(f"✗ Failed to process {folder_spec}")

    # Summary
    logger.info("\n" + "=" * 60)
    logger.info("DOWNLOAD SUMMARY")
    logger.info("=" * 60)
    logger.info(
        f"Successfully downloaded: {len(successful_downloads)}/{len(downloads)}"
    )

    if successful_downloads:
        logger.info("Successful downloads:")
        for folder_spec in successful_downloads:
            logger.info(f"  ✓ {folder_spec}")

    if failed_downloads:
        logger.error("Failed downloads:")
        for folder_spec in failed_downloads:
            logger.error(f"  ✗ {folder_spec}")
        logger.error("Model download failed!")
        return 1

    logger.info("Model download successful!")
    return 0


def main() -> int:
    """Run all initialization steps, return 1 if any failed."""
    results = {"models": init_models(), "uniprot": init_uniprot()}
    for name, code in results.items():
        logger.info(f"Init step '{name}': {'OK' if code == 0 else 'FAILED'}")
    return 0 if all(code == 0 for code in results.values()) else 1


if __name__ == "__main__":
    sys.exit(main())
