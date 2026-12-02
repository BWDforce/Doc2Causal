# Doc2Causal

[English](README.md) | [中文](README.zh-CN.md)

Doc2Causal 将一组工程文档构造为可承载证据、可移植到 RDF 的因果工件。当前实现 `D2C` 包含证据打包、作用范围感知验证、文档级别名归一化、规范投票、冲突/环仲裁、SHACL 校验，以及面向 Q1--Q7 的独立 SPARQL 查询访问。

## 功能概览

- 对多文档进行实体优先关系补全。
- 证据窗口打包与证据契约检查。
- 验证器支持、方向、作用范围和提升状态记录。
- 文档级别名归一化与规范投票。
- 保留冲突和环决策，并使其可查询。
- 与 PROV-O 对齐的来源记录。
- JSON Schema、JSON-LD、Turtle 和 SHACL 资产。
- 独立 SPARQL Q1--Q7 消费者。
- 为完成的工件生成 HTML 可视化界面。
## 仓库目录

```text
.
|-- D2C/
|   |-- d2c/          Python 包与命令行接口
|   |-- docs/         方法、实验与验证说明
|   |-- examples/     小型示例输入
|   |-- schema/       JSON Schema、JSON-LD 上下文、OWL 与 SHACL
|   |-- scripts/      实验与查询一致性启动脚本
|   |-- sparql/       Q1--Q7 查询契约
|   |-- tests/        回归测试
|   |-- tools/        消费者、重放、校验与分析工具
|   |-- config.json   默认 API/模型配置
|   `-- pyproject.toml
|-- datasets/         实验文档与原始 PDF\n|-- vendor/           LangExtract 运行时兼容层
|-- CITATION.cff
|-- LICENSE
|-- NOTICE.md
|-- README.md
|-- README.zh-CN.md
`-- requirements.txt
```

## 内置实验文档

实验使用的文档集已放入 `datasets/`：

| 语料组 | 输入目录 | 用途 |
|---|---|---|
| water | `datasets/controlled/water/documents/` | gold-by-construction 受控语料 |
| win95pts | `datasets/controlled/win95pts/documents/` | gold-by-construction 受控语料 |
| bp_texas_city | `datasets/csb/bp_texas_city/documents/` | 真实 CSB 报告组 |
| dust | `datasets/csb/dust/documents/` | 真实 CSB 报告组 |
| hotwork | `datasets/csb/hotwork/documents/` | 真实 CSB 报告组及案例研究 |
| macondo | `datasets/csb/macondo/documents/` | 真实 CSB 报告组 |
| reactive | `datasets/csb/reactive/documents/` | 真实 CSB 报告组 |
| west_fertilizer | `datasets/csb/west_fertilizer/documents/` | 真实 CSB 报告组 |

water 和 win95pts 各包含 5 个 JSON 文档以及 `gold_manifest.json`。六个 CSB 组包含抽取后的 JSON 文档，并在 `source_pdfs/` 中保存公开的 CSB 原始 PDF；抽取命令直接读取 `documents/*.json`，不直接读取 PDF。详细文件清单和使用命令见 `datasets/README.md` 与 `datasets/manifest.json`。
## 环境要求

- Git
- Python 3.10 或更高版本
- 兼容 OpenAI chat-completions 协议的模型端点与 API key
- 已转换为纯文本、并按下方格式组织的多文档输入

当前默认配置使用兼容端点上的 `deepseek-v4.1-flash-1017`。API key 只从环境变量读取，不要写入 JSON 配置或提交到 Git。

## 1. 从零安装

### Windows 命令提示符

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

### Linux 或 macOS

```bash
git clone https://github.com/BWDforce/Doc2Causal.git
cd Doc2Causal
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python -m pip install -e D2C
```

检查命令行接口是否可用：

```bat
python -m d2c --help
```
## 2. 配置 API key 与模型端点

默认配置文件是 `D2C/config.json`，程序从环境变量 `DEEPSEEK_API_KEY` 读取密钥。

Windows 命令提示符：

```bat
set "DEEPSEEK_API_KEY=<your-api-key>"
```

Windows PowerShell：

```powershell
$env:DEEPSEEK_API_KEY = "<your-api-key>"
```

Linux 或 macOS：

```bash
export DEEPSEEK_API_KEY="<your-api-key>"
```

如果使用 DeepSeek 官方配置，将命令中的配置路径改为：

```bat
D2C\config.deepseek-official.json
```

不要把真实 API key 写进 JSON 文件，也不要提交到仓库。

## 3. 准备多文档输入

创建一个目录，每个输入文档对应一个 JSON 文件。程序会按文件名排序读取所有 `.json` 文件，忽略 `provenance.json` 和以下划线 `_` 开头的文件。

每个文件至少包含标题和完整正文：

```json
{
  "title": "事故调查报告",
  "summary": "文档的完整正文。请包含描述事件、条件、设备、操作和因果主张的相关段落。"
}
```

也可以使用 `text` 字段代替 `summary`。`title` 可以是字符串，也可以是 `{"en": "..."}` 这样的对象。PDF、扫描件或 Office 文档需要先转换为纯文本，再写入 JSON。

示例目录：

```text
my_documents/
|-- 01_incident_report.json
|-- 02_maintenance_record.json
`-- 03_operator_statement.json
```

## 4. 运行抽取并构建因果工件

从仓库根目录运行完整流程，包括抽取、验证、工件构建和可视化生成：

```bat
python -m d2c lang7-run ^
  --input-dir my_documents ^
  --out-dir outputs\demo ^
  --config D2C\config.json ^
  --theme "engineering incident analysis" ^
  --temperature 0.3
```

Linux 或 macOS 使用反斜杠续行：

```bash
python -m d2c lang7-run \
  --input-dir my_documents \
  --out-dir outputs/demo \
  --config D2C/config.json \
  --theme "engineering incident analysis" \
  --temperature 0.3
```

该命令依次完成：

1. 多文档抽取与实体优先补全。
2. 证据打包、语义与方向验证。
3. 别名归一化与规范文档投票。
4. 冲突与环仲裁。
5. 工件校验、RDF 往返和 Q1--Q7 查询检查。
6. 生成 HTML 可视化界面。

默认配置启用内容寻址抽取缓存。需要强制重新抽取时使用 `--refresh-content-cache`；需要完全关闭缓存时使用 `--no-content-cache`。
## 5. 打开可视化界面

Windows 命令提示符：

```bat
start "" "outputs\demo\visualization.html"
```

Windows PowerShell：

```powershell
Start-Process .\outputs\demo\visualization.html
```

Linux 或 macOS：

```bash
xdg-open outputs/demo/visualization.html
# 或
open outputs/demo/visualization.html
```

输出目录结构：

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

## 6. 校验和查询结果

校验生成的工件：

```bat
python -m d2c validate ^
  --artifact outputs\demo\artifact.json ^
  --output outputs\demo\validation_report.json
```

查询某条边的 Q6 状态：

```bat
python -m d2c query ^
  --artifact outputs\demo\artifact.json ^
  --query Q6 ^
  --edge-id "urn:d2c:edge:<edge-id>"
```

单独导出 JSON-LD 与 Turtle：

```bat
python -m d2c export ^
  --artifact outputs\demo\artifact.json ^
  --out-dir outputs\demo\exchange
```

使用独立 RDF 消费者查询导出的 Turtle：

```bat
python D2C\tools\sparql_consumer.py ^
  --input outputs\demo\exchange\artifact.ttl ^
  --output outputs\demo\exchange\answers.json
```

## 7. 常见问题

### `ModuleNotFoundError: No module named 'd2c'`

确认虚拟环境已激活，并重新执行：

```bat
python -m pip install -e D2C
```

### API 认证或连接失败

确认当前终端窗口已经设置 `DEEPSEEK_API_KEY`，并检查所选配置中的 `extractor.base_url` 与 `verifier.base_url`。

### 没有找到输入文档

确认输入目录中存在 `.json` 文件，并且文件名不是以下划线 `_` 开头。

### 抽取被重复执行

默认内容缓存位于 `D2C/.cache/content-addressed`。需要主动重新抽取时使用 `--refresh-content-cache`；不希望使用缓存时使用 `--no-content-cache`。

## 测试安装

```bat
python -m pytest D2C\tests -q
```

如果本机没有第三方语料或历史实验产物，相关数据依赖测试会自动跳过。

## 引用与许可

引用信息见 `CITATION.cff`。本仓库使用 MIT License，第三方组件说明见 `LICENSE` 与 `NOTICE.md`。