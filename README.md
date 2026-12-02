# Doc2Causal

[English](README.md) | [中文](README.zh-CN.md)

Doc2Causal converts a collection of engineering documents into an evidence-bearing, RDF-portable causal artifact. The current implementation, `D2C`, combines evidence packaging, scope-aware verification, document-level alias normalization, canonical voting, conflict/cycle arbitration, SHACL validation, and independent SPARQL access to Q1--Q7.

## What is included

- Entity-first relation completion over multiple documents.
- Evidence-window packaging and evidence-contract checks.
- Verifier support, direction, scope, and promotion state.
- Document-level alias normalization and canonical voting.
- Conflict and cycle decisions that remain queryable.
- PROV-O-aligned provenance records.
- JSON Schema, JSON-LD, Turtle, and SHACL assets.
- An independent SPARQL Q1--Q7 consumer.
- A generated HTML visualization for one completed artifact.

## Repository layout

```text
.
|-- D2C/
|   |-- d2c/          Python package and CLI
|   |-- docs/         Method, experiment, and validation notes
|   |-- examples/     Small example inputs
|   |-- schema/       JSON Schema, JSON-LD context, OWL, and SHACL
|   |-- scripts/      Experiment and parity launchers
|   |-- sparql/       Q1--Q7 query contract
|   |-- tests/        Regression tests
|   |-- tools/        Consumer, replay, validation, and analysis tools
|   |-- config.json   Default API/model configuration
|   `-- pyproject.toml
|-- datasets/         Experiment documents and source PDFs\n|-- vendor/           LangExtract runtime compatibility stack
|-- CITATION.cff
|-- LICENSE
|-- NOTICE.md
|-- README.md
|-- README.zh-CN.md
`-- requirements.txt
```

## Bundled experiment documents

The exact document sets used in the experiments are included under `datasets/`:

| Group | Input | Purpose |
|---|---|---|
| water | `datasets/controlled/water/documents/` | gold-by-construction controlled corpus |
| win95pts | `datasets/controlled/win95pts/documents/` | gold-by-construction controlled corpus |
| bp_texas_city | `datasets/csb/bp_texas_city/documents/` | real CSB report group |
| dust | `datasets/csb/dust/documents/` | real CSB report group |
| hotwork | `datasets/csb/hotwork/documents/` | real CSB report group and case study |
| macondo | `datasets/csb/macondo/documents/` | real CSB report group |
| reactive | `datasets/csb/reactive/documents/` | real CSB report group |
| west_fertilizer | `datasets/csb/west_fertilizer/documents/` | real CSB report group |

Each controlled corpus provides five JSON documents and a `gold_manifest.json`. Each CSB group provides the extracted JSON documents plus its original public CSB PDFs under `source_pdfs/`; the extraction command consumes `documents/*.json`, not the PDFs directly. See `datasets/README.md` and `datasets/manifest.json` for the complete inventory and usage commands.
## Requirements

- Git
- Python 3.10 or newer
- An OpenAI-compatible chat-completions endpoint and API key
- Documents converted to plain text for the input format described below

The current default configuration uses `deepseek-v4.1-flash-1017` through the configured compatible endpoint. The API key is read from an environment variable and must not be committed to Git.

## 1. Clone and install from zero

### Windows Command Prompt

```bat
git clone https://github.com/BWDforce/Doc2Causal.git
cd Doc2Causal
py -3.10 -m venv .venv
.venv\Scripts\activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e D2C
```

### Windows PowerShell

```powershell
git clone https://github.com/BWDforce/Doc2Causal.git
Set-Location .\Doc2Causal
py -3.10 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e D2C
```

### Linux or macOS

```bash
git clone https://github.com/BWDforce/Doc2Causal.git
cd Doc2Causal
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e D2C
```

Check that the CLI is available:

```bat
python -m d2c --help
```

## 2. Configure the API key and endpoint

The default configuration is `D2C/config.json`. It reads the key from `DEEPSEEK_API_KEY`.

Windows Command Prompt:

```bat
set "DEEPSEEK_API_KEY=<your-api-key>"
```

Windows PowerShell:

```powershell
$env:DEEPSEEK_API_KEY = "<your-api-key>"
```

Linux or macOS:

```bash
export DEEPSEEK_API_KEY="<your-api-key>"
```

To use the official DeepSeek configuration instead of the default compatible endpoint:

```bat
python -m d2c lang7-run ^
  --config D2C\config.deepseek-official.json ^
  --input-dir my_documents ^
  --out-dir outputs\demo
```

Never store an API key in a JSON configuration file or commit it to the repository.

## 3. Prepare multiple input documents

Create one directory containing one JSON file per document. The loader processes all `.json` files in sorted filename order and ignores `provenance.json` and filenames beginning with `_`.

Each document should contain a readable title and the full document text:

```json
{
  "title": "Incident report",
  "summary": "The complete text of the document. Include the passages that describe the events, conditions, equipment, and causal claims."
}
```

The loader also accepts `text` instead of `summary`. The `title` field may be a string or an object such as `{"en": "..."}`. Convert PDFs, scanned reports, or office documents to plain text before creating the JSON files.

Example directory:

```text
my_documents/
|-- 01_incident_report.json
|-- 02_maintenance_record.json
`-- 03_operator_statement.json
```

## 4. Run extraction and build the causal artifact

From the repository root, run the complete extraction, verification, artifact construction, and visualization pipeline:

```bat
python -m d2c lang7-run ^
  --input-dir my_documents ^
  --out-dir outputs\demo ^
  --config D2C\config.json ^
  --theme "engineering incident analysis" ^
  --temperature 0.3
```

On Linux or macOS, use `\` line continuation instead of `^`:

```bash
python -m d2c lang7-run \
  --input-dir my_documents \
  --out-dir outputs/demo \
  --config D2C/config.json \
  --theme "engineering incident analysis" \
  --temperature 0.3
```

The command performs:

1. Multi-document extraction and entity-first completion.
2. Evidence packaging and semantic/direction verification.
3. Alias normalization and canonical-document voting.
4. Conflict and cycle arbitration.
5. Artifact validation, RDF round-trip, and Q1--Q7 query checks.
6. HTML visualization generation.

The default configuration enables the content-addressed extraction cache. Use `--refresh-content-cache` to force a fresh extraction or `--no-content-cache` to disable the cache for a run.

## 5. Open the visualization

On Windows Command Prompt:

```bat
start "" "outputs\demo\visualization.html"
```

On Windows PowerShell:

```powershell
Start-Process .\outputs\demo\visualization.html
```

On Linux or macOS:

```bash
xdg-open outputs/demo/visualization.html
# or
open outputs/demo/visualization.html
```

The output directory contains:

```text
outputs/demo/
|-- artifact.json
|-- artifact.jsonld
|-- artifact.ttl
|-- lang7/
|-- pipeline_summary.json
|-- query_report.json
|-- validation_report.json
`-- visualization.html
```

## 6. Validate and query the result

Validate the generated artifact:

```bat
python -m d2c validate ^
  --artifact outputs\demo\artifact.json ^
  --output outputs\demo\validation_report.json
```

List an artifact's edges and inspect a Q1--Q7 result:

```bat
python -m d2c query ^
  --artifact outputs\demo\artifact.json ^
  --query Q6 ^
  --edge-id "urn:d2c:edge:<edge-id>"
```

Export a standalone JSON-LD/Turtle bundle:

```bat
python -m d2c export ^
  --artifact outputs\demo\artifact.json ^
  --out-dir outputs\demo\exchange
```

The independent RDF consumer can also query an exported Turtle artifact:

```bat
python D2C\tools\sparql_consumer.py ^
  --input outputs\demo\exchange\artifact.ttl ^
  --output outputs\demo\exchange\answers.json
```

## 7. Common issues

### `ModuleNotFoundError: No module named 'd2c'`

Activate the virtual environment and run the editable installation again:

```bat
python -m pip install -e D2C
```

### API authentication or connection error

Check that `DEEPSEEK_API_KEY` is set in the same terminal, and verify the `extractor.base_url` and `verifier.base_url` values in the selected configuration.

### No documents found

Confirm that the input directory contains `.json` files, and that their names do not begin with `_`.

### Extraction is repeated

The default content cache is in `D2C/.cache/content-addressed`. Use `--refresh-content-cache` when a fresh extraction is intentional, or `--no-content-cache` to disable caching.

## Test the installation

```bat
python -m pytest D2C\tests -q
```

The tests that require third-party corpora or previously generated artifacts are skipped when those files are not present.

## Citation and license

Citation metadata is in `CITATION.cff`. The repository is distributed under the MIT License; see `LICENSE` and `NOTICE.md`.