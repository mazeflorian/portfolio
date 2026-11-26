from .. import db
from sqlalchemy import UUID as SqlUUID, String, Boolean, DateTime, func 
from sqlalchemy.orm import Mapped, mapped_column
from uuid import UUID, uuid4
from werkzeug.security import generate_password_hash, check_password_hash
from datetime import datetime as dt, timezone 

class User(db.Model):
    id:Mapped[UUID] = mapped_column(SqlUUID, primary_key=True, default=uuid4, nullable=False)
    email:Mapped[str] = mapped_column(String(length=50), unique=True, nullable=False)
    firstname:Mapped[str] = mapped_column(String(length=50), nullable=True)
    lastname:Mapped[str] = mapped_column(String(length=50), nullable=True)
    is_active:Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    is_banned:Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    password_hash:Mapped[str] = mapped_column(String, nullable=False)
    last_login:Mapped[dt] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    created_at:Mapped[dt] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False) 
    updated_at:Mapped[dt] = mapped_column(DateTime(timezone=True), nullable=False)

    @property
    def password():
        raise Exception('Password is write-only')

    @password.setter
    def password(self, val):
        self.password_hash = generate_password_hash(val, 'Script', 16)
    
    def check_password(self, val):
        return check_password_hash(self.password_hash, val)