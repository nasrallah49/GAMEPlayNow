from pydantic import BaseModel, ConfigDict
from uuid import UUID
from datetime import datetime
from typing import Optional

class GameBase(BaseModel):
    name: str
    description: Optional[str] = None
    is_active: bool = True

class GameCreate(GameBase):
    pass

class GameRead(GameBase):
    id: UUID
    created_at: datetime
    
    model_config = ConfigDict(from_attributes=True)
