import { employees, sleep } from "../repository/data.js";

// 1. Mengambil data karyawan
export async function findEmployee() {
  await sleep(300);

  return employees;
}
