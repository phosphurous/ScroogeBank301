import { useMutation } from "@tanstack/react-query";
import { chatbotService } from "./axios";

export type ChatRequest = {
    message: string
}

export type ChatResponse = {
  response: string
}

export function sendChatbot() {
  return useMutation({
    mutationFn: async (messageData: ChatRequest) => {
      const response = await chatbotService.post<ChatResponse>("chat", messageData);
      console.log(response);
      return response.data;
    },
  });
}
