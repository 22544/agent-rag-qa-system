#!/bin/bash

echo "Starting model training with LLaMA-Factory..."

llamafactory-cli train \
    --model_name_or_path Qwen/Qwen3-0.6B-Base \
    --dataset_dir ../data/ \
    --output_dir ../output/ \
    --stage sft \
    --do_train \
    --use_lora \
    --lora_rank 16 \
    --per_device_train_batch_size 2 \
    --gradient_accumulation_steps 4 \
    --learning_rate 2e-4 \
    --num_train_epochs 3 \
    --fp16

echo "Training complete!"
