from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from uuid import UUID
from typing import List

from ..core.database import get_db
from ..models.game import Game
from ..schemas.game import GameCreate, GameRead

router = APIRouter(prefix="/games", tags=["Games"])

@router.post("/", response_model=GameRead, status_code=status.HTTP_201_CREATED)
async def create_game(game_in: GameCreate, db: AsyncSession = Depends(get_db)):
    db_game = Game(**game_in.model_dump())
    db.add(db_game)
    await db.commit()
    await db.refresh(db_game)
    return db_game

@router.get("/", response_model=List[GameRead])
async def read_games(skip: int = 0, limit: int = 100, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Game).offset(skip).limit(limit))
    return result.scalars().all()

@router.get("/{game_id}", response_model=GameRead)
async def read_game(game_id: UUID, db: AsyncSession = Depends(get_db)):
    game = await db.get(Game, game_id)
    if not game:
        raise HTTPException(status_code=404, detail="Game not found")
    return game

@router.patch("/{game_id}", response_model=GameRead)
async def update_game(game_id: UUID, game_in: GameCreate, db: AsyncSession = Depends(get_db)):
    db_game = await db.get(Game, game_id)
    if not db_game:
        raise HTTPException(status_code=404, detail="Game not found")
    
    update_data = game_in.model_dump(exclude_unset=True)
    for key, value in update_data.items():
        setattr(db_game, key, value)
    
    db.add(db_game)
    await db.commit()
    await db.refresh(db_game)
    return db_game

@router.delete("/{game_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_game(game_id: UUID, db: AsyncSession = Depends(get_db)):
    game = await db.get(Game, game_id)
    if not game:
        raise HTTPException(status_code=404, detail="Game not found")
    
    await db.delete(game)
    await db.commit()
    return None
