#!/bin/bash
# prepare_offline_on_rocky9.sh
# Rocky Linux 9 인터넷 연결된 서버에서 실행

set -e

echo "=== Rocky Linux 9에서 오프라인 패키지 준비 ==="

# Python 버전 확인
PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
echo "현재 Python 버전: $PYTHON_VERSION"

if [[ ! "$PYTHON_VERSION" == "3.12.9" ]]; then
    echo "⚠️  경고: Python 3.12.9가 아닙니다 (현재: $PYTHON_VERSION)"
    echo "폐쇄망에서도 동일한 버전을 사용해야 합니다."
fi

# 작업 디렉토리 생성
WORK_DIR="python312_offline_rocky9"
rm -rf $WORK_DIR
mkdir -p $WORK_DIR/packages
cd $WORK_DIR

echo ""
echo "📦 패키지 다운로드 시작..."
echo "⚠️  TensorFlow/Keras 제외됨"
echo ""

# pip 업그레이드
python3 -m pip install --upgrade pip

# pip, setuptools, wheel 다운로드
echo "📦 pip, setuptools, wheel 다운로드..."
python3 -m pip download pip setuptools wheel -d packages/

# 일반 패키지 다운로드 (TensorFlow 제외)
echo "📦 메인 패키지 다운로드..."
python3 -m pip download \
    absl-py==2.3.1 \
    accelerate==1.11.0 \
    aiohappyeyeballs==2.6.1 \
    aiohttp==3.13.1 \
    aiosignal==1.4.0 \
    astunparse==1.6.3 \
    attrs==25.4.0 \
    certifi==2025.10.5 \
    charset-normalizer==3.4.4 \
    click==8.3.0 \
    contourpy==1.3.3 \
    cycler==0.12.1 \
    datasets==4.0.0 \
    dill==0.3.8 \
    filelock==3.19.1 \
    flatbuffers==25.9.23 \
    fonttools==4.60.1 \
    frozenlist==1.8.0 \
    fsspec==2025.3.0 \
    gast==0.6.0 \
    google-pasta==0.2.0 \
    grpcio==1.76.0 \
    h5py==3.15.1 \
    hf-xet==1.1.10 \
    huggingface-hub==0.35.3 \
    idna==3.11 \
    Jinja2==3.1.6 \
    joblib==1.5.2 \
    kiwisolver==1.4.9 \
    lightgbm==4.6.0 \
    Markdown==3.9 \
    markdown-it-py==4.0.0 \
    MarkupSafe==2.1.5 \
    matplotlib==3.10.7 \
    mdurl==0.1.2 \
    mpmath==1.3.0 \
    multidict==6.7.0 \
    multiprocess==0.70.16 \
    networkx==3.5 \
    nltk==3.9.1 \
    numpy==2.3.3 \
    opt_einsum==3.4.0 \
    optree==0.17.0 \
    packaging==25.0 \
    pandas==2.2.2 \
    patsy==1.0.2 \
    pillow==11.3.0 \
    propcache==0.4.1 \
    protobuf==6.33.0 \
    psutil==7.1.2 \
    psycopg2-binary==2.9.11 \
    pyarrow==21.0.0 \
    Pygments==2.19.2 \
    PyMySQL==1.1.2 \
    pyparsing==3.2.5 \
    python-dateutil==2.9.0.post0 \
    pytz==2025.2 \
    PyYAML==6.0.3 \
    regex==2025.10.23 \
    requests==2.32.5 \
    rich==14.2.0 \
    safetensors==0.6.2 \
    scikit-learn==1.6.1 \
    scipy==1.16.2 \
    seaborn==0.13.2 \
    six==1.17.0 \
    statsmodels==0.14.5 \
    sympy==1.14.0 \
    threadpoolctl==3.6.0 \
    tokenizers==0.22.1 \
    tqdm==4.67.1 \
    transformers==4.57.0 \
    triton==3.5.0 \
    typing_extensions==4.15.0 \
    tzdata==2025.2 \
    urllib3==2.5.0 \
    Werkzeug==3.1.3 \
    wrapt==2.0.0 \
    xgboost==3.1.1 \
    xxhash==3.6.0 \
    yarl==1.22.0 \
    -d packages/

# PyTorch + CUDA 12.6 다운로드
echo "📦 PyTorch 2.9.0 + CUDA 12.6 다운로드..."
python3 -m pip download \
    torch==2.9.0+cu126 \
    torchaudio==2.9.0+cu126 \
    torchvision==0.24.0+cu126 \
    --index-url https://download.pytorch.org/whl/cu126 \
    -d packages/

# NVIDIA CUDA 라이브러리 다운로드
echo "📦 NVIDIA CUDA 라이브러리 다운로드..."
python3 -m pip download \
    nvidia-cublas-cu12==12.6.4.1 \
    nvidia-cuda-cupti-cu12==12.6.80 \
    nvidia-cuda-nvrtc-cu12==12.6.77 \
    nvidia-cuda-runtime-cu12==12.6.77 \
    nvidia-cudnn-cu12==9.10.2.21 \
    nvidia-cufft-cu12==11.3.0.4 \
    nvidia-cufile-cu12==1.11.1.6 \
    nvidia-curand-cu12==10.3.7.77 \
    nvidia-cusolver-cu12==11.7.1.2 \
    nvidia-cusparse-cu12==12.5.4.2 \
    nvidia-cusparselt-cu12==0.7.1 \
    nvidia-nccl-cu12==2.27.5 \
    nvidia-nvjitlink-cu12==12.6.85 \
    nvidia-nvshmem-cu12==3.3.20 \
    nvidia-nvtx-cu12==12.6.77 \
    -d packages/

echo ""
echo "✅ 다운로드 완료!"
echo "다운로드된 파일 수: $(ls packages/ | wc -l)"
echo "전체 용량: $(du -sh packages/ | awk '{print $1}')"

# requirements.txt 생성
cat > requirements.txt << 'EOF'
absl-py==2.3.1
accelerate==1.11.0
aiohappyeyeballs==2.6.1
aiohttp==3.13.1
aiosignal==1.4.0
astunparse==1.6.3
attrs==25.4.0
certifi==2025.10.5
charset-normalizer==3.4.4
click==8.3.0
contourpy==1.3.3
cycler==0.12.1
datasets==4.0.0
dill==0.3.8
filelock==3.19.1
flatbuffers==25.9.23
fonttools==4.60.1
frozenlist==1.8.0
fsspec==2025.3.0
gast==0.6.0
google-pasta==0.2.0
grpcio==1.76.0
h5py==3.15.1
hf-xet==1.1.10
huggingface-hub==0.35.3
idna==3.11
Jinja2==3.1.6
joblib==1.5.2
kiwisolver==1.4.9
lightgbm==4.6.0
Markdown==3.9
markdown-it-py==4.0.0
MarkupSafe==2.1.5
matplotlib==3.10.7
mdurl==0.1.2
mpmath==1.3.0
multidict==6.7.0
multiprocess==0.70.16
networkx==3.5
nltk==3.9.1
numpy==2.3.3
opt_einsum==3.4.0
optree==0.17.0
packaging==25.0
pandas==2.2.2
patsy==1.0.2
pillow==11.3.0
propcache==0.4.1
protobuf==6.33.0
psutil==7.1.2
psycopg2-binary==2.9.11
pyarrow==21.0.0
Pygments==2.19.2
PyMySQL==1.1.2
pyparsing==3.2.5
python-dateutil==2.9.0.post0
pytz==2025.2
PyYAML==6.0.3
regex==2025.10.23
requests==2.32.5
rich==14.2.0
safetensors==0.6.2
scikit-learn==1.6.1
scipy==1.16.2
seaborn==0.13.2
six==1.17.0
statsmodels==0.14.5
sympy==1.14.0
threadpoolctl==3.6.0
tokenizers==0.22.1
tqdm==4.67.1
transformers==4.57.0
triton==3.5.0
typing_extensions==4.15.0
tzdata==2025.2
urllib3==2.5.0
Werkzeug==3.1.3
wrapt==2.0.0
xgboost==3.1.1
xxhash==3.6.0
yarl==1.22.0
torch==2.9.0+cu126
torchaudio==2.9.0+cu126
torchvision==0.24.0+cu126
nvidia-cublas-cu12==12.6.4.1
nvidia-cuda-cupti-cu12==12.6.80
nvidia-cuda-nvrtc-cu12==12.6.77
nvidia-cuda-runtime-cu12==12.6.77
nvidia-cudnn-cu12==9.10.2.21
nvidia-cufft-cu12==11.3.0.4
nvidia-cufile-cu12==1.11.1.6
nvidia-curand-cu12==10.3.7.77
nvidia-cusolver-cu12==11.7.1.2
nvidia-cusparse-cu12==12.5.4.2
nvidia-cusparselt-cu12==0.7.1
nvidia-nccl-cu12==2.27.5
nvidia-nvjitlink-cu12==12.6.85
nvidia-nvshmem-cu12==3.3.20
nvidia-nvtx-cu12==12.6.77
EOF

# 설치 스크립트 생성
cat > install.sh << 'INSTALL_SCRIPT'
#!/bin/bash

set -e

echo "╔════════════════════════════════════════════════════════╗"
echo "║   Rocky Linux 9 Python 패키지 오프라인 설치 (venv)    ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Python 버전 확인
echo "🔍 환경 확인 중..."
PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
echo "Python 버전: $PYTHON_VERSION"

if [[ ! "$PYTHON_VERSION" == "3.12.9" ]]; then
    echo -e "${YELLOW}⚠️  경고: Python 3.12.9가 아닙니다 (현재: $PYTHON_VERSION)${NC}"
    echo "호환성 문제가 발생할 수 있습니다."
    read -p "계속 진행하시겠습니까? (y/n): " confirm
    if [[ "$confirm" != "y" ]]; then
        echo "설치 취소됨"
        exit 1
    fi
fi

# OS 확인
if [ -f /etc/rocky-release ]; then
    echo "OS: $(cat /etc/rocky-release)"
elif [ -f /etc/redhat-release ]; then
    echo "OS: $(cat /etc/redhat-release)"
else
    echo -e "${YELLOW}⚠️  Rocky Linux가 아닌 것 같습니다${NC}"
fi

echo ""
echo "📦 가상환경 생성 중..."
VENV_NAME="ai_log_auto"

# 기존 venv가 있으면 삭제 확인
if [ -d "$VENV_NAME" ]; then
    echo -e "${YELLOW}⚠️  기존 가상환경 '$VENV_NAME'이 존재합니다.${NC}"
    read -p "삭제하고 새로 만드시겠습니까? (y/n): " confirm
    if [[ "$confirm" == "y" ]]; then
        rm -rf "$VENV_NAME"
        echo "기존 가상환경 삭제됨"
    else
        echo "설치 취소됨"
        exit 1
    fi
fi

# 가상환경 생성
python3 -m venv "$VENV_NAME"
echo -e "${GREEN}✅ 가상환경 '$VENV_NAME' 생성 완료${NC}"

# 가상환경 활성화
source "$VENV_NAME/bin/activate"
echo -e "${GREEN}✅ 가상환경 활성화됨${NC}"

echo ""
echo "📦 pip 업그레이드 중..."
pip install --no-index --find-links=packages --upgrade pip setuptools wheel

echo ""
echo "📦 패키지 설치 시작..."
echo "이 작업은 5-10분 정도 소요될 수 있습니다..."
echo ""

# 전체 패키지 설치
pip install --no-index --find-links=packages -r requirements.txt

echo ""
echo -e "${GREEN}✅ 설치 완료!${NC}"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 설치된 주요 패키지:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
pip list | grep -E "torch|transformers|numpy|pandas|scikit-learn"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📍 가상환경 위치: $(pwd)/$VENV_NAME"
echo ""
echo "🚀 사용 방법:"
echo "   1. 가상환경 활성화: source $VENV_NAME/bin/activate"
echo "   2. Python 사용: python3 또는 python"
echo "   3. 가상환경 종료: deactivate"
echo ""
echo "💡 검증 스크립트 실행:"
echo "   source $VENV_NAME/bin/activate"
echo "   python3 verify.py"
echo ""
INSTALL_SCRIPT

chmod +x install.sh

# 검증 스크립트 생성
cat > verify.py << 'VERIFY_SCRIPT'
#!/usr/bin/env python3
"""설치 검증 스크립트"""

import sys

def test_imports():
    """주요 패키지 import 테스트"""
    tests = [
        ("numpy", "NumPy"),
        ("pandas", "Pandas"),
        ("sklearn", "Scikit-learn"),
        ("torch", "PyTorch"),
        ("transformers", "Transformers"),
        ("h5py", "HDF5"),
        ("matplotlib", "Matplotlib"),
    ]
    
    print("=" * 60)
    print("패키지 Import 테스트")
    print("=" * 60)
    
    failed = []
    for module, name in tests:
        try:
            __import__(module)
            print(f"✅ {name:20s} - OK")
        except ImportError as e:
            print(f"❌ {name:20s} - FAILED: {e}")
            failed.append(name)
    
    print("=" * 60)
    
    if failed:
        print(f"\n⚠️  실패한 패키지: {', '.join(failed)}")
        return False
    else:
        print("\n✅ 모든 패키지가 정상적으로 설치되었습니다!")
        return True

def test_cuda():
    """CUDA 가용성 테스트"""
    try:
        import torch
        print(f"\n🔧 PyTorch 버전: {torch.__version__}")
        print(f"🔧 CUDA 사용 가능: {torch.cuda.is_available()}")
        if torch.cuda.is_available():
            print(f"   CUDA 버전: {torch.version.cuda}")
            print(f"   GPU 개수: {torch.cuda.device_count()}")
            print(f"   GPU 이름: {torch.cuda.get_device_name(0)}")
    except Exception as e:
        print(f"\n⚠️  CUDA 확인 실패: {e}")

if __name__ == "__main__":
    success = test_imports()
    test_cuda()
    sys.exit(0 if success else 1)
VERIFY_SCRIPT

chmod +x verify.py

# README 생성
cat > README.md << 'README'
# Rocky Linux 9 Python 패키지 오프라인 설치 (venv)

## 준비 환경
- **다운로드 환경**: Rocky Linux 9 (인터넷 연결)
- **설치 대상**: Rocky Linux 9 (폐쇄망)

## 시스템 요구사항

- **OS**: Rocky Linux 9.x (RHEL 9 계열)
- **Python**: 3.12.9
- **아키텍처**: x86_64
- **CUDA**: 12.6 (GPU 사용 시)

## 패키지 정보

- **PyTorch**: 2.9.0+cu126
- **CUDA**: 12.6
- **TensorFlow**: 제외됨

## 설치 전 준비사항 (폐쇄망에서)

### 1. Python 3.12.9 설치 확인
```bash
python3 --version
```

### 2. 필수 시스템 패키지 설치
```bash
sudo dnf install -y \
    gcc gcc-c++ \
    postgresql-devel \
    libffi-devel \
    openssl-devel \
    bzip2-devel \
    readline-devel \
    sqlite-devel
```

### 3. CUDA 12.6 설치 확인 (GPU 사용 시)
```bash
nvidia-smi
```

## 설치 방법 (폐쇄망에서)

### 1. 압축 해제
```bash
tar -xzf python312_offline_rocky9.tar.gz
cd python312_offline_rocky9/
```

### 2. 자동 설치 (venv 자동 생성)
```bash
chmod +x install.sh
./install.sh
```

### 3. 가상환경 활성화
```bash
source ai_log_auto/bin/activate
```

### 4. 검증
```bash
python3 verify.py
```

### 5. 사용 완료 후
```bash
deactivate
```

## 매번 사용할 때
```bash
# 작업 시작
cd python312_offline_rocky9/
source ai_log_auto/bin/activate

# Python 작업
python3 your_script.py

# 작업 종료
deactivate
```

## 패키지 목록

- **딥러닝**: PyTorch 2.9.0+cu126
- **NLP**: Transformers, NLTK, Tokenizers
- **데이터**: Pandas, NumPy, HDF5, PyArrow
- **ML**: Scikit-learn, XGBoost, LightGBM
- **시각화**: Matplotlib, Seaborn
- **DB**: psycopg2-binary, PyMySQL

⚠️  TensorFlow/Keras는 제외되었습니다
README

# 압축까지 자동으로
cd ..
echo ""
echo "📦 압축 파일 생성 중..."
tar -czf python312_offline_rocky9.tar.gz python312_offline_rocky9/

echo ""
echo "✅ 최종 완료!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📦 생성된 파일: python312_offline_rocky9.tar.gz"
echo "📊 파일 크기: $(du -sh python312_offline_rocky9.tar.gz | awk '{print $1}')"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🚀 다음 단계:"
echo "1. python312_offline_rocky9.tar.gz를 폐쇄망 Rocky Linux 9로 전송"
echo "2. 폐쇄망에서:"
echo "   tar -xzf python312_offline_rocky9.tar.gz"
echo "   cd python312_offline_rocky9"
echo "   ./install.sh"
echo "   source ai_log_auto/bin/activate"
echo ""
