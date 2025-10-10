import { useState } from "react";
import { FloatButton, Drawer, List, Input, Button } from "antd";
import { CommentOutlined } from "@ant-design/icons";
import { sendChatbot } from "../api/chat.query";

interface Message {
  role: "user" | "bot";
  content: string;
}

export default function Chatbot() {
  const [open, setOpen] = useState(false);
  const [messages, setMessages] = useState<Message[]>([]);
  const [input, setInput] = useState("");
  const { mutate } = sendChatbot();

  const sendMessage = async () => {
    if (!input.trim()) return;

    // add user message
    const userMsg: Message = { role: "user", content: input };
    setMessages((prev) => [...prev, userMsg]);

    mutate(
      { message: input },
      {
        onSuccess: (data) => {
          const botMsg: Message = {
            role: "bot",
            content: data.response,
          };

          setMessages((prev) => [...prev, botMsg]);
        },
        onError: (error: Error) => {
          setMessages((prev) => [
            ...prev,
            { role: "bot", content: "⚠️ Something went wrong. Please try again. " },
          ]);
          console.log(error.message);
        },
      }
    );

    setInput("");
  };

  return (
    <>
      {/* Floating Button */}
      <FloatButton
        shape="circle"
        type="primary"
        onClick={() => setOpen(true)}
        style={{ right: 24, bottom: 24 }}
        icon={<CommentOutlined />}
      />

      {/* Chat Window */}
      <Drawer
        title="Chat Assistant"
        placement="right"
        onClose={() => setOpen(false)}
        open={open}
        width={350}
        footer={
          <div style={{ display: "flex", gap: 8 }}>
            <Input
              value={input}
              onChange={(e) => setInput(e.target.value)}
              onPressEnter={sendMessage}
              placeholder="Type your message..."
            />
            <Button type="primary" onClick={sendMessage}>
              Send
            </Button>
          </div>
        }
      >
        <List
          dataSource={messages}
          split={false}
          renderItem={(msg) => (
            <List.Item className="border-none p-1">
              <div
                className={`flex w-full ${
                  msg.role === "user" ? "justify-end" : "justify-start"
                }`}
              >
                <div
                  className={`max-w-[70%] rounded-2xl px-3 py-2 whitespace-pre-wrap ${
                    msg.role === "user"
                      ? "bg-blue-500 text-white"
                      : "bg-gray-200 text-black"
                  }`}
                >
                  {msg.content}
                </div>
              </div>
            </List.Item>
          )}
        />
      </Drawer>
    </>
  );
}
