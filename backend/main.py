
from typing import Literal

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

# Create the FastAPI application
app = FastAPI(
    title="CloudOps Incident Management API",
    version="1.0.0"
)
# Allow React frontend to access FastAPI
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173"],
    allow_credentials=True,
    allow_methods=["GET", "POST", "PATCH"],
    allow_headers=["*"],
)
# API 1: Application homepage
@app.get("/")
def home():
    return {
        "message": "Welcome to CloudOps Incident Management API"
    }

# API 2: Application health check
@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "service": "cloudops-backend"
    }


# Incident request model
class IncidentCreate(BaseModel):
    title: str = Field(min_length=1)
    severity: Literal["Low", "Medium", "High", "Critical"]


# Incident status update model
class IncidentStatusUpdate(BaseModel):
    status: Literal["Open", "Investigating", "Resolved"]


# Temporary in-memory database
incidents = []
next_incident_id = 1


# API 3: Retrieve all incidents
@app.get("/incidents")
def get_incidents():
    return incidents


# API 4: Create a new incident
@app.post("/incidents", status_code=201)
def create_incident(incident: IncidentCreate):
    global next_incident_id

    if not incident.title.strip():
        raise HTTPException(
            status_code=400,
            detail="Incident title cannot be empty"
        )

    new_incident = {
        "id": next_incident_id,
        "title": incident.title.strip(),
        "severity": incident.severity,
        "status": "Open"
    }

    incidents.append(new_incident)
    next_incident_id += 1

    return new_incident


# API 5: Update incident status
@app.patch("/incidents/{incident_id}")
def update_incident(
    incident_id: int,
    update: IncidentStatusUpdate
):
    for incident in incidents:
        if incident["id"] == incident_id:
            incident["status"] = update.status
            return incident

    raise HTTPException(
        status_code=404,
        detail="Incident not found"
    )
# API 6: Get incident by ID
@app.get("/incidents/{incident_id}")
def get_incident_by_id(incident_id: int):
    for incident in incidents:
        if incident["id"] == incident_id:
            return incident

    raise HTTPException(
        status_code=404,
        detail="Incident not found"
    )