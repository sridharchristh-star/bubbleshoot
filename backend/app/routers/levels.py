
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Level

router = APIRouter(
    prefix="/api/v1/levels",
    tags=["Levels"]
)


@router.get("")
def get_levels(db: Session = Depends(get_db)):

    levels = (
        db.query(Level)
        .filter(Level.status == "published")
        .order_by(Level.sort_order)
        .all()
    )

    return [
        {
            "id": level.id,
            "title": level.title,
            "difficulty": level.difficulty,
            "version": level.version
        }
        for level in levels
    ]


@router.get("/{level_id}")
def get_level(
    level_id: int,
    db: Session = Depends(get_db)
):

    level = (
        db.query(Level)
        .filter(
            Level.id == level_id,
            Level.status == "published"
        )
        .first()
    )

    if not level:
        raise HTTPException(
            status_code=404,
            detail="Level not found"
        )

    return {
        "level_id": level.id,
        "title": level.title,
        "difficulty": level.difficulty,
        "version": level.version,
        "grid": level.layout["grid"],
        "layout": level.layout["layout"],
        "settings": level.settings
    }
