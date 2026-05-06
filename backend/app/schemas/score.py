from pydantic import BaseModel, ConfigDict, Field
from uuid import UUID
from datetime import datetime
from typing import Optional

class ScoreBase(BaseModel):
    user_id: UUID
    game_id: UUID
    points: int = Field(..., ge=0, le=1000000)
    rank: Optional[int] = None

class ScoreCreate(ScoreBase):
    pass

class ScoreRead(ScoreBase):
    id: UUID
    submitted_at: datetime
    
    model_config = ConfigDict(from_attributes=True)

class LeaderboardRead(ScoreRead):
    pseudo: Optional[str] = None
    avatar_url: Optional[str] = None
