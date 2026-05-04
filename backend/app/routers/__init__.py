from .game_router import router as game_router
from .user_router import router as user_router
from .score_router import router as score_router

__all__ = ["game_router", "user_router", "score_router"]
