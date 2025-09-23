import { useQuery } from "@tanstack/react-query";
import { clientService } from "./axios";

export function getClients() {
  return useQuery({
    queryKey: ["clients"],
    queryFn: async () => {
      const response = await clientService.get("/clients");
      return response.data;
    },
  });
}

export function getClientById(clientId: string) {
  return useQuery({
    queryKey: ["client", clientId],
    queryFn: async () => {
      const response = await clientService.get(`/clients/${clientId}`);
      return response.data;
    },
    enabled: !!clientId,
  });
}


// export function getClients() {
//   return useQuery({
//     queryKey: ["clients"],
//     queryFn: async () => {
//       // mock data
//       return [
//         {
//           clientId: "1",
//           firstName: "Zelda",
//           lastName: "Hyrule",
//           dateOfBirth: "1990-05-15",
//           gender: "Female",
//           email: "zelda.hyrule@example.com",
//           phoneNo: "91234567",
//           address: "123 Orchard Road",
//           city: "Singapore",
//           state: "Singapore",
//           country: "Singapore",
//           postalCode: "238888",
//         },
//         {
//           clientId: "2",
//           firstName: "Kratos",
//           lastName: "Spartan",
//           dateOfBirth: "1985-11-02",
//           gender: "Male",
//           email: "kratos@example.com",
//           phoneNo: "98765432",
//           address: "456 Clementi Ave",
//           city: "Singapore",
//           state: "Singapore",
//           country: "Singapore",
//           postalCode: "120456",
//         },
//       ];
//     },
//   });
// }

// export function getClientById(clientId: string) {
//   return useQuery({
//     queryKey: ["client", clientId],
//     queryFn: async () => {
//       const dummyClients = [
//         {
//           clientId: "1",
//           firstName: "Zelda",
//           lastName: "Hyrule",
//           dateOfBirth: "1990-05-15",
//           gender: "Female",
//           email: "zelda.hyrule@example.com",
//           phoneNo: "91234567",
//           address: "123 Orchard Road",
//           city: "Singapore",
//           state: "Singapore",
//           country: "Singapore",
//           postalCode: "238888",
//         },
//         {
//           clientId: "2",
//           firstName: "Kratos",
//           lastName: "Spartan",
//           dateOfBirth: "1985-11-02",
//           gender: "Male",
//           email: "kratos@example.com",
//           phoneNo: "98765432",
//           address: "456 Clementi Ave",
//           city: "Singapore",
//           state: "Singapore",
//           country: "Singapore",
//           postalCode: "120456",
//         },
//       ];
//       return dummyClients.find((c) => c.clientId === clientId);
//     },
//     enabled: !!clientId,
//   });
// }