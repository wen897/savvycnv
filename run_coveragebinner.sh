#!/bin/bash

# 输入输出目录
INPUT_DIR="/data/liyaowen/software/xin-ICR96-bam"
OUTPUT_DIR="/data/liyaowen/software/savvycnv-ICR96/CoverageBinner"
THREADS=8                               # 使用的 CPU 线程数

# 参数设置
BIN_SIZE=200  # 每个 bin 的大小
MMQ=30        # 最低映射质量
INCLUDE_DOUBLE_CLIP=true  # 是否包含双端裁剪读取
EXCLUDE_SECONDARY=true    # 是否排除辅助读取

mkdir -p "$OUTPUT_DIR"

# 扫描目录下所有 .marked.bam 文件
for input_file in "$INPUT_DIR"/*.marked.bam
do
    # 提取文件名（去掉路径和扩展名）
    filename=$(basename "$input_file" .marked.bam)
    output_file="${OUTPUT_DIR}/${filename}.coverageBinner"

    # 使用文件名作为示例名称
    SAMPLE_NAME="$filename"

    echo "正在处理 $SAMPLE_NAME ..."

    # 设置包含双端裁剪读取的选项
    if [ "$INCLUDE_DOUBLE_CLIP" = true ]; then
        INCLUDE_OPTION="-includeDoubleClip"
    else
        INCLUDE_OPTION=""
    fi

    # 设置排除辅助读取的选项
    if [ "$EXCLUDE_SECONDARY" = true ]; then
        EXCLUDE_OPTION="-excludeSecondary"
    else
        EXCLUDE_OPTION=""
    fi

    # 运行 CoverageBinner 处理 BAM 文件
    java -Xmx1g -cp "/data/liyaowen/SavvySuite-master:/data/liyaowen/gatk-4.6.2.0/gatk-package-4.6.2.0-local.jar" CoverageBinner \
        -d "$BIN_SIZE" \
        -mmq "$MMQ" \
        -s "$SAMPLE_NAME" \
        $INCLUDE_OPTION $EXCLUDE_OPTION \
        "$input_file" > "$output_file"
done

echo "所有 BAM 文件处理完成！"
