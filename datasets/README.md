# Bundled Experiment Documents

This directory contains the document corpora used by the controlled and CSB experiments.

## Layout

```text
datasets/
|-- manifest.json
|-- controlled/
|   |-- water/
|   |   |-- documents/        five input JSON documents
|   |   `-- gold_manifest.json
|   `-- win95pts/
|       |-- documents/
|       `-- gold_manifest.json
`-- csb/
    |-- bp_texas_city/
    |   |-- documents/        extracted input JSON documents
    |   |-- source_pdfs/      original public CSB PDFs
    |   `-- corpus_summary.json
    |-- dust/
    |   |-- documents/
    |   `-- source_pdfs/
    |-- hotwork/
    |   |-- documents/
    |   `-- source_pdfs/
    |-- macondo/
    |   |-- documents/
    |   |-- source_pdfs/
    |   `-- corpus_summary.json
    |-- reactive/
    |   |-- documents/
    |   `-- source_pdfs/
    `-- west_fertilizer/
        |-- documents/
        |-- source_pdfs/
        `-- corpus_summary.json
```

`manifest.json` gives the theme, document list, and source-PDF list for each group.

## What the programs consume

The extraction command consumes only the `documents/*.json` files. Each file contains:

```json
{
  "title": "Document title",
  "summary": "Full document text used for extraction."
}
```

`source_pdfs/` is supplied for provenance and manual inspection. The `gold_manifest.json` files in `controlled/` contain gold-by-construction evaluation metadata and are not passed to `lang7-run`.

## Run one corpus

From the repository root:

```bat
python -m d2c lang7-run ^
  --input-dir datasets\controlled\water\documents ^
  --out-dir outputs\water-demo ^
  --config D2C\config.json ^
  --theme "industrial water treatment plant process"
```

Run a CSB group:

```bat
python -m d2c lang7-run ^
  --input-dir datasets\csb\hotwork\documents ^
  --out-dir outputs\hotwork-demo ^
  --config D2C\config.json ^
  --theme "CSB hot work tank explosion incident reports"
```

The output includes `artifact.json`, `artifact.jsonld`, `artifact.ttl`, validation and query reports, and `visualization.html`.

## Corpus roles

- `water` and `win95pts` are gold-by-construction controlled corpora. They are used for edge-level F1 and semantic-support checks.
- The six CSB groups are real-world report collections. They have no complete gold causal graph and are used for contract-level interoperability, evidence coverage, Q1--Q7 coverage, and the hot-work case study.

The CSB PDFs are public U.S. Chemical Safety Board investigation reports. The extracted JSON files are selected text windows derived from those reports and are the inputs used by the experiments.