### vLLM in Docker Container on M1/M2 Macs (CPU only)

## Prerequisites
- Docker installed on your M1/M2 Mac.
- A compatible vLLM model downloaded (e.g., TinyLlama-1.1B-Chat-v1.0). You can find models at [Hugging Face](https://huggingface.co/models).
- Store the model in a local directory, e.g., `/Users/<you>/Models/TinyLlama-1.1B-Chat-v1.0`.

## Building the image
Takes a couple of minutes to build, but it actually works on M1/M2 Macs.

```bash
docker build --no-cache -t vllm-cpu-m2:entry .
``` 

## Running the image

To run the Docker image, use the following command, replacing the model path with your local model directory:

```bash
 docker run --rm -p 8000:8000 --shm-size=2g \
  -e OMP_NUM_THREADS=6 \
  -v /Users/jangerritsen/Models/TinyLlama-1.1B-Chat-v1.0:/model \
  vllm-cpu-m2:entry \
  --model /model \
  --dtype float32 --host 0.0.0.0 --port 8000 \
  --max-model-len 512 --max-num-batched-tokens 512 \
  -O 0 --compilation-config.custom_ops '[]' \
  --enforce-eager
```

## Further exploration
This project was intended to explore the feasibility of running vLLM on M1/M2 Macs. While it works, performance may not be optimal for production use. 
I had planned to use LLama-3-8B, but that did not fit in memory of my 64Gb MacBook Pro.