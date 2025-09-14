"use client";

import { useEffect, useState } from "react";
import { getUser } from "./actions";

type User = {
  id: number;
  name: string;
  email: string;
};

export default function UserPage() {
  const [user, setUser] = useState<User | null>(null);

  useEffect(() => {
    getUser().then((user) => setUser(user));
  }, []);

  return <div>{user?.name}</div>;
}