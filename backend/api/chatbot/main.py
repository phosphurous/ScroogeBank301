import os

import requests
from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from google import genai
from google.genai import types
from pydantic import BaseModel
from fastapi import Header, HTTPException, status
import socket

app = FastAPI()

# Load .env file
load_dotenv()

origins = [os.getenv("FRONTEND_ORIGIN")]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],  # Allow all HTTP methods
    allow_headers=["*"],  # Allow all headers
)

BACKEND_SERVICE = os.getenv("BACKEND_SERVICE", "http://localhost:8080")
CLIENT_SERVICE = BACKEND_SERVICE + "/api/client"
USER_SERVICE = BACKEND_SERVICE + "/api/users"

get_all_clients_function = {
    "name": "get_all_clients",
    "description": "Returns paginated information of all clients belonging to the agent.",
    "parameters": {
        "type": "object",
        "properties": {
            "page": {
                "type": "string",
                "description": "Page number starting from 0",
            },
            "size": {
                "type": "string",
                "description": "Number of records in a page",
            },
            "q": {
                "type": "string",
                "description": "Search for client first name or last name",
            },
        },
        "required": [],
    },
}

generate_draft_function = {
    "name": "generate_draft",
    "description": "Generates a draft message or email based on the given context.",
    "parameters": {
        "type": "object",
        "properties": {
            "message": {
                "type": "string",
                "description": "Details for the draft, e.g. 'Send a follow-up email to the client about the meeting.'"
            }
        },
        "required": ["message"]
    }
}

# Configure the client and tools
client = genai.Client()
tools = types.Tool(function_declarations=[get_all_clients_function, generate_draft_function])
config = types.GenerateContentConfig(tools=[tools])

def get_task_info():
    metadata_uri = os.getenv("ECS_CONTAINER_METADATA_URI_V4")
    if metadata_uri:
        md = requests.get(metadata_uri).json()
        ip = md["Networks"][0]["IPv4Addresses"][0]
        return ip
    return "unknown"

@app.get("/api/chatbot")
async def root():
    return {"message": "Hello World"}

@app.get("/api/chatbot/health")
async def health():
    """
    Health check:
    - verifies GEMINI_API_KEY presence
    - optionally pings CLIENT_SERVICE /api/health (2s timeout)
    Returns 200 when healthy, 503 with checks when unhealthy.
    """
    checks = {"ok": True}

    if os.getenv("GEMINI_API_KEY"):
        checks["gemini_api_key"] = "ok"
    else:
        checks["gemini_api_key"] = "missing"
        checks["ok"] = False

    # if CLIENT_SERVICE:
    #     try:
    #         resp = requests.get(f"{CLIENT_SERVICE}/api/health", timeout=2)
    #         checks["client_service_status"] = resp.status_code
    #         if resp.status_code != 200:
    #             checks["ok"] = False
    #     except Exception as e:
    #         checks["client_service_error"] = str(e)
    #         checks["ok"] = False
    # else:
    #     checks["client_service"] = "not_configured"

    if not checks["ok"]:
        raise HTTPException(status_code=503, detail=checks)
    

    return {"status": "healthy", "checks": checks, "ip": get_task_info(), "client_service": CLIENT_SERVICE, "user_service": USER_SERVICE}

def verify_token(authorization: str = Header(...)):
    """Verify bearer token with User Service"""
    if not authorization.startswith("Bearer "):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid authorization header"
        )
    
    try:
        response = requests.get(
            f"{USER_SERVICE}/authenticated",
            headers={"Authorization": authorization},
            timeout=5.0
        )
        
        if response.status_code != 200:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Authentication failed"
            )
        
        data = response.json()
        
        if data.get("data") is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid or expired token"
            )
        
        return data["data"]  # Returns {username, groups, attributes}
        
    except HTTPException:
        raise
    except requests.exceptions.RequestException as e:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=f"User service unavailable: {str(e)}"
        )
    
class ChatRequest(BaseModel):
    message: str

@app.post("/api/chatbot/chat")
async def chat(req: ChatRequest, authorization: str = Header(...),):
    user_info = verify_token(authorization)
    print(f"Authenticated user: {user_info}")

    # Define user prompt
    contents = [types.Content(role="user", parts=[types.Part(text=req.message)])]

    response = client.models.generate_content(
        model="gemini-2.5-flash",
        contents=contents,
        config=config,
    )

    candidate = response.candidates[0].content.parts[0]

    # Check for a function call
    if candidate.function_call:
        func_name = candidate.function_call.name
        func_args = candidate.function_call.args

        print(f"Function to call: {func_name}")
        print(f"Arguments: {func_args}")

        FUNCTION_MAP = {
            "get_all_clients": lambda args: requests.get(
                f"{CLIENT_SERVICE}/clients",
                headers={"Authorization": authorization},
                params={
                    "page": args.get("page", 0),
                    "size": args.get("size", 10),
                    "q": args.get("q", ""),
                },
            ).json(),
            "generate_draft": lambda args: args.get("message")
        }

        if func_name in FUNCTION_MAP:
            result = FUNCTION_MAP[func_name](func_args)
            print(result)

            function_response_part = types.Part.from_function_response(
                name=func_name,
                response={"result": result},
            )

            # Append function call and result of the function execution to contents
            contents.append(
                response.candidates[0].content
            )  # Append the content from the model's response.
            contents.append(
                types.Content(role="user", parts=[function_response_part])
            )  # Append the function response

            final_response = client.models.generate_content(
                model="gemini-2.5-flash",
                config=config,
                contents=contents,
            )
            print(final_response.text)
            return {"response": final_response.text}
    else:
        print("No function call found in the response.")
        print(response.text)
        return {"response": response.text}