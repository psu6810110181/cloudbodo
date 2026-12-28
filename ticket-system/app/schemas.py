from datetime import datetime
from typing import Optional
from pydantic import BaseModel

# --- User & Auth ---
class UserCreate(BaseModel):
    username: str
    password: str
    role: Optional[str] = "user"  # "user" หรือ "admin"

class UserOut(BaseModel):
    id: int
    username: str
    role: str

    class Config:
        from_attributes = True

class Token(BaseModel):
    access_token: str
    token_type: str
    role: str
    username: str

# --- Ticket ---
class TicketCreate(BaseModel):
    title: str
    description: Optional[str] = None
    image_url: Optional[str] = None

class TicketUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    image_url: Optional[str] = None
    status: Optional[str] = None

class TicketOut(BaseModel):
    id: int
    user_id: int
    title: str
    description: Optional[str]
    image_url: Optional[str]
    status: str
    created_at: datetime

    class Config:
        from_attributes = True