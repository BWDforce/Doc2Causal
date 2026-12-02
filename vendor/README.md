# Runtime Compatibility Stack

This directory contains the LangExtract-based compatibility code required by the
current D2C extraction pipeline:

- `multi_extract/run_multi_langextract_2.py`: extraction helper used by the
  embedded extraction flow;
- `pipeline.py`: compatibility engine wiring;
- `src/`: engine modules;
- `langextract/`: vendored Google LangExtract runtime (Apache-2.0).

Only the runtime subset required by the current implementation is included.