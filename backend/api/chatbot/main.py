import os

import requests
from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from google import genai
from google.genai import types
from pydantic import BaseModel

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

CLIENT_SERVICE = os.getenv("CLIENT_SERVICE")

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

FUNCTION_MAP = {
    "get_all_clients": lambda args: requests.get(
        f"{CLIENT_SERVICE}/api/clients",
        params={
            "page": args.get("page", 0),
            "size": args.get("size", 10),
            "q": args.get("q", ""),
        },
    ).json()
}

# Configure the client and tools
client = genai.Client()
tools = types.Tool(function_declarations=[get_all_clients_function])
config = types.GenerateContentConfig(tools=[tools])


@app.get("/")
async def root():
    return {"message": "Hello World"}


class ChatRequest(BaseModel):
    message: str


@app.post("/chat")
async def chat(req: ChatRequest):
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

class DraftRequest(BaseModel):
    message: str

@app.post("/draft")
async def generate_draft(req: DraftRequest):
    # Send the context to Gemini
    response = client.models.generate_content(
        model="gemini-2.5-flash",
        contents=[
            types.Content(
                role="user",
                parts=[
                    types.Part(text=f"Write a professional draft message for the following context: {req.message}")
                ]
            )
        ]
    )

    return {"draft": response.text}