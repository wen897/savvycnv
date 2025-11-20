### SavvyCNV_ICR96_检测-pipeline

###### SavvyCNV下载地址：rdemolgen/SavvySuite: Suite of tools for analysing off-target reads to find CNVs, homozygous regions, and shared haplotypes

###### A3

###### 环境：savvycnv

###### 工具：XShell

###### SavvyCNV 检测结果：/data/liyaowen/software/savvycnv-ICR96/output/cnv_list.csv

1.将bam文件转化成coverageBinner文件

代码地址：/data/liyaowen/software/savvycnv-ICR96/jiaoben/run_coveragebinner.sh

结果地址：/data/liyaowen/software/savvycnv-ICR96/CoverageBinner

```markup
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

```

2.对coverageBinner文件进行CNV分析

代码地址：/data/liyaowen/software/savvycnv-ICR96/jiaoben/CNV.sh

```markup
#!/bin/bash
# ========================
# SavvyCNV 批量分析脚本（无对照组，已修改参数）
# ========================

# 路径设置
CLASSPATH="/data/liyaowen/SavvySuite-master:/data/liyaowen/gatk-4.6.2.0/Jama-1.0.3.jar"
export CLASSPATH

# 参数设置
BIN_SIZE=200               # 改为 200，匹配日志 divider
TRANS_PROB=0.1             # 改为 0.1，匹配 mosaic 模式
CUTOFF=0.25
MAX_NOISE=0.3
MIN_READS=20
MIN_PROB=10
HOM_DEL_FLOOR=0.1

# 输入输出路径
INPUT_DIR="/data/liyaowen/software/savvycnv-ICR96/CoverageBinner"
OUTPUT_DIR="/data/liyaowen/software/savvycnv-ICR96/output"
mkdir -p "$OUTPUT_DIR"

# 自动获取所有 coverageBinner 文件（全部作为 case）
CASE_FILES=()
for f in "$INPUT_DIR"/*.coverageBinner; do
    CASE_FILES+=("$f")
done

TOTAL_SAMPLES=${#CASE_FILES[@]}
if [ "$TOTAL_SAMPLES" -lt 6 ]; then
  SV=0
else
  SV=5
fi

echo "检测到 $TOTAL_SAMPLES 个样本，将全部作为 case 进行 CNV 分析"
echo "奇异向量数量 (sv): $SV"

# 执行 CNV 分析（无 control 组）
java -Xmx30g SavvyCNV \
  -d $BIN_SIZE \
  -trans $TRANS_PROB \
  -cutoff $CUTOFF \
  -maxNoise $MAX_NOISE \
  -minReads $MIN_READS \
  -minProb $MIN_PROB \
  -homDelFloor $HOM_DEL_FLOOR \
  -sv $SV \
  -case "${CASE_FILES[@]}" \
  -data \
  -g \
  -headers \
  -mosaic \
  > "$OUTPUT_DIR/cnv_list.csv" 2> "$OUTPUT_DIR/log_messages.txt"

echo "CNV 分析已完成！结果已保存到: $OUTPUT_DIR"

```

