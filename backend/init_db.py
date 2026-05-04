import asyncio
from app.core.database import engine
from app.models.base import Base

# Import all models so they are registered with Base
from app.models.user import User
from app.models.game import Game
from app.models.score import Score

async def init_models():
    print("Creating database tables...")
    async with engine.begin() as conn:
        # Create all tables
        await conn.run_sync(Base.metadata.create_all)
    print("Database tables created successfully!")

if __name__ == "__main__":
    asyncio.run(init_models())
