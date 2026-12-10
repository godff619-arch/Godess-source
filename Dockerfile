FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# FFmpeg is required for audio playback; libopus and native build libraries
# support Discord voice dependencies.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        ffmpeg \
        libffi-dev \
        libopus0 \
        libsodium-dev \
        gcc \
        python3-dev \
    && rm -rf /var/lib/apt/lists/*

# yt-dlp's current YouTube extraction needs a supported JS runtime.
RUN curl -fsSL https://deno.land/install.sh | DENO_INSTALL=/usr/local sh
ENV PATH="/usr/local/bin:${PATH}"

WORKDIR /app
COPY requirements.txt ./requirements.txt
RUN python -m pip install --upgrade pip \
    && python -m pip install -r requirements.txt \
    && python -m pip check \
    && python -c "import discord, davey, yt_dlp; print('discord.py', discord.__version__); print('yt-dlp', yt_dlp.version.__version__); print('davey import OK')" \
    && ffmpeg -version >/dev/null \
    && deno --version

COPY . .
CMD ["python", "bot.py"]
