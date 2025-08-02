from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from health.health import router as health_router
from dashboard.dashboard import router as dashboard_router

app = FastAPI()
# Configure CORS for Next.js frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],  # Next.js dev server
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(health_router)
app.include_router(dashboard_router)

@app.get("/")
def read_root():
    return {"message": "Hello, World!"}