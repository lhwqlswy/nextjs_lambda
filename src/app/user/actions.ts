"use server";

export async function getUser() {
  const user = await fetch("https://jsonplaceholder.typicode.com/users/1");
  return user.json();
}