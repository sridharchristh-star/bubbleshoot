from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers import levels

app = FastAPI(
    title="Bubble Shooter API",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST", "PUT", "DELETE"],
    allow_headers=["Authorization", "Content-Type"]
)

app.include_router(levels.router)


@app.get("/")
def health():
    return {
        "status": "running",
        "application": "Bubble Shooter API"
    }


@app.get("/health")
def health_check():
    return {"status": "healthy"}
