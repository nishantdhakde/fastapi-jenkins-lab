
from fastapi import FastAPI

app = FastAPI(title="Jenkins CI/CD Lab")


@app.get("/")
def home():
    return {
        "message": "FastAPI application is running",
        "status": "success"
    }


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/multiply")
def multiply(a: int, b: int):
    return {
        "a": a,
        "b": b,
        "result": a * b
    }
