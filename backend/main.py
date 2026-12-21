from typing import Literal

from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from database import Base, engine, get_db
from models import Incident

app = FastAPI(
    title="CloudOps Incident Management API",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173"],
    allow_credentials=True,
    allow_methods=["GET", "POST", "PATCH"],
    allow_headers=["*"],
)


@app.on_event("startup")
def create_tables():
    Base.metadata.create_all(bind=engine)


@app.get("/")
def home():
    return {
        "message": "Welcome to CloudOps Incident Management API"
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "service": "cloudops-backend",
    }


class IncidentCreate(BaseModel):
    title: str = Field(min_length=1)
    severity: Literal["Low", "Medium", "High", "Critical"]


class IncidentStatusUpdate(BaseModel):
    status: Literal["Open", "Investigating", "Resolved"]


@app.get("/incidents")
def get_incidents(db: Session = Depends(get_db)):
    return db.scalars(select(Incident)).all()


@app.post("/incidents", status_code=201)
def create_incident(
    incident: IncidentCreate,
    db: Session = Depends(get_db),
):
    if not incident.title.strip():
        raise HTTPException(
            status_code=400,
            detail="Incident title cannot be empty",
        )

    new_incident = Incident(
        title=incident.title.strip(),
        severity=incident.severity,
        status="Open",
    )

    db.add(new_incident)
    db.commit()
    db.refresh(new_incident)

    return new_incident


@app.patch("/incidents/{incident_id}")
def update_incident(
    incident_id: int,
    update: IncidentStatusUpdate,
    db: Session = Depends(get_db),
):
    incident = db.get(Incident, incident_id)

    if incident is None:
        raise HTTPException(
            status_code=404,
            detail="Incident not found",
        )

    incident.status = update.status
    db.commit()
    db.refresh(incident)

    return incident


@app.get("/incidents/{incident_id}")
def get_incident_by_id(
    incident_id: int,
    db: Session = Depends(get_db),
):
    incident = db.get(Incident, incident_id)

    if incident is None:
        raise HTTPException(
            status_code=404,
            detail="Incident not found",
        )

    return incident