import { useState } from "react";
import { FloatButton, Drawer, List, Avatar, Input, Button } from "antd";
import { CommentOutlined } from '@ant-design/icons'

interface Message {
  role: "user" | "bot";
  content: string;
}

export default function Chatbot() {
  const [open, setOpen] = useState(false);
  const [messages, setMessages] = useState<Message[]>([]);
  const [input, setInput] = useState("");

  const sendMessage = () => {
    if (!input.trim()) return;
    const userMsg: Message = { role: "user", content: input };
    setMessages([...messages, userMsg]);

    // simulate bot response
    setTimeout(() => {
      const botMsg: Message = { role: "bot", content: "Hello! I’m your assistant." };
      setMessages((prev) => [...prev, botMsg]);
    }, 500);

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
          renderItem={(msg) => (
            <List.Item>
              <List.Item.Meta
                avatar={<Avatar>{msg.role === "user" ? "U" : "B"}</Avatar>}
                description={msg.content}
              />
            </List.Item>
          )}
        />
      </Drawer>
    </>
  );
}
