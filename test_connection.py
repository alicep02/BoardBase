from dotenv import load_dotenv
import os
import psycopg2

load_dotenv()

if not os.getenv("DATABASE_URL"):
    raise SystemExit("DATABASE_URL is not set. Add it to your .env file.")

conn = psycopg2.connect(os.getenv("DATABASE_URL"))
print("Connected successfully!")
conn.close()