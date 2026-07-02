# 智能体互联 RAG 问答系统

探索纯模型、纯 RAG、微调模型、微调模型+RAG 四种方案在智能体互联场景下的问答效果对比实验。

## 🏗️ 技术架构

```
数据层 → 模型层 → 部署层 → 应用层
  │        │        │        │
PDF解析  LoRA微调  GGUF量化  RAGFlow
  │        │        │        │
QA提取   Qwen3-0.6B Ollama   Agent
```

## 🛠️ 技术栈

- **数据构建**: Easy Dataset
- **模型微调**: LLaMA-Factory, LoRA
- **模型量化**: llama.cpp, GGUF (Q4_K_M)
- **模型部署**: Ollama
- **RAG框架**: RAGFlow
- **基座模型**: Qwen3-0.6B-Base

## 📁 项目结构

```
.
├── data/                    # 数据集目录
│   └── datasets-DD1Skm0a2z2T-alpaca-2026-06-28.json
├── docs/                    # 原始文档（手动移动 PDF 文件到此）
│   ├── 总体架构.pdf
│   ├── 智能体交互.pdf
│   ├── 智能体发现.pdf
│   ├── 智能体工具调用.pdf
│   ├── 智能体描述.pdf
│   ├── 身份码.pdf
│   └── 身份管理.pdf
├── config/                  # 配置文件
│   └── Modelfile            # Ollama 模型配置
├── scripts/                 # 脚本文件
│   ├── convert_to_gguf.sh   # GGUF转换脚本
│   └── train.sh             # 微调脚本模板
├── README.md
└── .gitignore
```

## 🚀 快速开始

### 1. 环境准备

```bash
# 安装依赖
pip install llamafactory llama-cpp-python

# 安装 Ollama
curl -fsSL https://ollama.com/install.sh | sh
```

### 2. 数据准备

使用 Easy Dataset 对 `docs/` 目录下的 PDF 文件进行解析，生成指令微调数据集。

### 3. 模型微调

```bash
llamafactory-cli train \
    --model_name_or_path Qwen/Qwen3-0.6B-Base \
    --dataset_dir data/ \
    --output_dir output/ \
    --stage sft \
    --do_train \
    --use_lora \
    --lora_rank 16 \
    --per_device_train_batch_size 2 \
    --gradient_accumulation_steps 4 \
    --learning_rate 2e-4 \
    --num_train_epochs 3 \
    --fp16
```

### 4. 模型导出与量化

```bash
# 合并 LoRA 适配器
llamafactory-cli export \
    --model_name_or_path Qwen/Qwen3-0.6B-Base \
    --adapter_name_or_path output/ \
    --output_dir merged/

# 转换为 GGUF
python -m llama_cpp.convert \
    --input merged/ \
    --output model.gguf \
    --quantize q4_k_m
```

### 5. Ollama 部署

```bash
# 创建模型
ollama create qwen3-0.6b-finetuned -f config/Modelfile

# 测试
ollama run qwen3-0.6b-finetuned "你好"
```

### 6. RAGFlow 配置

在 RAGFlow 中配置 Ollama 作为模型提供商：
- API Base: `http://localhost:11434`
- Model Name: `qwen3-0.6b-finetuned`

## 📊 实验结果

| 方案 | 效果评分 | 说明 |
|------|----------|------|
| 纯模型 | ⭐⭐ | 缺乏领域知识 |
| 纯 RAG | ⭐⭐⭐ | 检索相关但生成能力有限 |
| 微调模型 | ⭐⭐⭐⭐ | 领域知识强但无实时信息 |
| **微调+RAG** | ⭐⭐⭐⭐⭐ | **最优**，兼顾领域知识与检索能力 |

## 📝 结论

**微调模型 + RAG** 方案效果最优，能够同时兼顾领域知识的准确性和外部信息的检索能力，是智能体互联垂直领域问答系统的最佳实践方案。

## 📄 License

MIT License

## 📧 联系方式

如有问题，请提交 Issue 或联系作者。
