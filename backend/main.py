
# Import FastAPI to create our backend application
from fastapi import FastAPI

# Create the FastAPI application
app = FastAPI(
    title="CloudOps Incident Management API",
    version="1.0.0"
)

# API endpoint 1: Application homepage
@app.get("/")
def home():
    return {
        "message": "Welcome to CloudOps Incident Management API"
    }

# API endpoint 2: Application health check
@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "service": "cloudops-backend"
    }
