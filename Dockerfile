# Dockerfile for Assembly Spinlock Demo
FROM --platform=linux/amd64 ubuntu:22.04

# Configure proxy for apt
ARG http_proxy
ARG https_proxy
ARG HTTP_PROXY
ARG HTTPS_PROXY
ARG no_proxy
ARG NO_PROXY

# Set proxy environment variables
ENV http_proxy=${http_proxy}
ENV https_proxy=${https_proxy}
ENV HTTP_PROXY=${HTTP_PROXY}
ENV HTTPS_PROXY=${HTTPS_PROXY}
ENV no_proxy=${no_proxy}
ENV NO_PROXY=${NO_PROXY}

# Install necessary tools
RUN apt-get update && apt-get install -y \
    gcc \
    nasm \
    make \
    gdb \
    vim \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy source files
COPY . .

# Configure GDB for container debugging
RUN echo "set disable-randomization off" >> /root/.gdbinit && \
    echo "set print pretty on" >> /root/.gdbinit && \
    echo "set disassembly-flavor intel" >> /root/.gdbinit

# Build the project
RUN make

# Default command
CMD ["make", "run"]
