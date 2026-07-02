#!/bin/bash

echo "Converting HuggingFace model to GGUF format..."

# 确保 llama.cpp 已安装
if [ ! -d "llama.cpp" ]; then
    echo "Cloning llama.cpp..."
    git clone https://github.com/ggerganov/llama.cpp.git
    cd llama.cpp
    make
    cd ..
fi

# 转换为 GGUF Q4_K_M
python3 llama.cpp/convert_hf_to_gguf.py \
    --input ../Models/Qwen3-0.6B-Base \
    --outfile model.gguf \
    --quantize q4_k_m

echo "Conversion complete!"
