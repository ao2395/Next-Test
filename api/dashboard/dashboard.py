from fastapi import APIRouter
from pydantic import BaseModel
import json
import os
from google import genai
from dotenv import load_dotenv
from pathlib import Path
class Story(BaseModel):
    story: str

router = APIRouter()
load_dotenv()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
client = genai.Client(api_key=GEMINI_API_KEY)
@router.post("/dashboard")
def dashboard(story: Story):
    print(GEMINI_API_KEY)
    print(story.story)
    return {"story": generate_story(story)}


def generate_story(story: str):
    response = client.models.generate_content(
    model="gemini-2.5-flash",
    contents="Generate a story about " + story.story + " in 100 words"
)
    print(response.text)
    return response.text