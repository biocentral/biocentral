# biocentral_server

Compute functionality for biocentral. Provided via a dockerized FastAPI server.

## Usage

Learn how to best use the _biocentral_server_ functionality for your use case
by taking the [tour](https://tour.biocentral.cloud/)!

Or check out the [API](https://pypi.org/project/biocentral-api/) or [Frontend](https://app.biocentral.cloud)
directly.

## Features and modules

These are the currently provided modules:

| Module          |                      Features                       | External Dependencies |
|-----------------|:---------------------------------------------------:| :-------------------: |
| active_learning | Active Learning for Protein Engineering / Screening |     [biotrainer]      |
| embeddings      |               Embed protein sequences               |     [biotrainer]      |
| ppi             |       Work with protein-protein interactions        |     [hvi_toolkit]     |
| predict         |     Create predictions from pre-trained models      |   [TMbed], [VespaG]   |
| custom_models   |   Train and evaluate models trained on embeddings   |     [biotrainer]      |
| proteins        |               Work with protein data                |       [taxoniq]       |

[biotrainer]: https://github.com/sacdallago/biotrainer
[hvi_toolkit]: https://github.com/SebieF/hvi_toolkit
[taxoniq]: https://github.com/taxoniq/taxoniq
[TMbed]: https://github.com/BernhoferM/TMbed
[VespaG]: https://github.com/JSchlensok/VespaG/

## Installing and running

See the docs on [how to get started](https://docs.biocentral.cloud/biocentral_server) with biocentral_server.

For development, see the [development guide](/docs/Contributing/development_setup.md).

## Data

The `protein_analysis` endpoint uses a local, adapted copy of the 
[Swiss-Prot database from UniProt](https://ftp.uniprot.org/pub/databases/uniprot/knowledgebase/complete/).
The original and modified data is licensed under 
the [Creative Commons Attribution 4.0 International License](https://creativecommons.org/licenses/by-sa/4.0/) 
(see also [here](https://www.uniprot.org/help/license)).

## Citation

Please cite [our paper](https://doi.org/10.1016/j.jmb.2026.169673) if you are using _biocentral_ in your work:

```text
@Article{Franz2026,
  author    = {Franz, Sebastian and Olenyi, Tobias and Schloetermann, Paula and Smaoui, Amine and Jimenez-Soto, Luisa F. and Rost, Burkhard},
  journal   = {Journal of Molecular Biology},
  title     = {biocentral: embedding-based protein predictions},
  year      = {2026},
  issn      = {0022-2836},
  month     = jan,
  pages     = {169673},
  doi       = {10.1016/j.jmb.2026.169673},
  publisher = {Elsevier BV},
}
```
