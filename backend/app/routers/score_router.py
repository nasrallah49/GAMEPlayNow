from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, desc
from uuid import UUID
from typing import List, Optional

from ..core.database import get_db
from ..models.score import Score
from ..schemas.score import ScoreCreate, ScoreRead

router = APIRouter(prefix="/scores", tags=["Scores"])

@router.post("/", response_model=ScoreRead, status_code=status.HTTP_201_CREATED)
async def create_score(score_in: ScoreCreate, db: AsyncSession = Depends(get_db)):
    db_score = Score(**score_in.model_dump())
    db.add(db_score)
    await db.commit()
    await db.refresh(db_score)
    return db_score

@router.get("/", response_model=List[ScoreRead])
async def read_scores(
    game_id: Optional[UUID] = None, 
    user_id: Optional[UUID] = None, 
    limit: int = 10, 
    db: AsyncSession = Depends(get_db)
):
    query = select(Score)
    if game_id:
        query = query.where(Score.game_id == game_id)
    if user_id:
        query = query.where(Score.user_id == user_id)
    
    query = query.order_by(desc(Score.points)).limit(limit)
    result = await db.execute(query)
    return result.scalars().all()

@router.get("/leaderboard/{game_id}", response_model=List[ScoreRead])
async def get_leaderboard(game_id: UUID, limit: int = 10, db: AsyncSession = Depends(get_db)):
    query = select(Score).where(Score.game_id == game_id).order_by(desc(Score.points)).limit(limit)
    result = await db.execute(query)
    return result.scalars().all()
