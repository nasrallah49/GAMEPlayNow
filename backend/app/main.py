from fastapi import FastAPI, WebSocket
from fastapi.middleware.cors import CORSMiddleware

from .routers import game_router, user_router, score_router

app = FastAPI(title="Urgent Games API", version="1.0.0")

# Register Routers
app.include_router(game_router, prefix="/api")
app.include_router(user_router, prefix="/api")
app.include_router(score_router, prefix="/api")


# CORS Middleware for Flutter
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Adjust for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"message": "Welcome to Urgent Games API"}
@app.get("/health")
async def health_check() -> dict:
    """Endpoint simple pour vérifier que le serveur tourne."""
    return {"status": "ok"}


@app.websocket("/ws/leaderboard")
async def websocket_endpoint(websocket: WebSocket):
    await websocket.accept()
    try:
        while True:
            data = await websocket.receive_text()
            await websocket.send_text(f"Message text was: {data}")
    except Exception as e:
        print(f"WebSocket Error: {e}")
