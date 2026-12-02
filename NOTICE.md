# Third-party notices

## Current implementation: D2C

D2C is a research implementation derived from the Causal Cartographer
project and the authors' subsequent document-to-artifact work. The base
Causal Cartographer code is distributed under the MIT License; see `LICENSE`.

The current implementation depends on third-party Python packages including
`rdflib`, `pyshacl`, `networkx`, `sentence-transformers`, `requests`, `scipy`,
and `tqdm`. Each dependency is distributed under its own license.

## Runtime compatibility stack

The `vendor/langextract/` directory contains the Apache-2.0 licensed
LangExtract runtime used by the current extraction pipeline. See
`vendor/langextract/LICENSE` and the accompanying README for details. The
`vendor/src/` and `vendor/pipeline.py` files provide compatibility wiring for
the current D2C runtime.

## Data

`datasets/controlled/` contains the synthetic gold-by-construction documents used
in the controlled experiments. `datasets/csb/` contains the extracted input
documents and public U.S. Chemical Safety Board investigation PDFs used in the
CSB experiments. Generated artifacts, caches, and experiment outputs are not
included. Users remain responsible for complying with the source materials
licenses and attribution requirements.