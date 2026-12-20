import { businessTrips, employees, sleep } from "../repository/data.js";
import { calculateDays } from "../utils/date.js";
import { PERIOD } from "../config/payroll.js";

// 3. Menghitung tunjangan perjalanan dinas
export async function calculateBusinessTrip(employeeId) {
  await sleep(300);

  const emp = employees.find((emp) => emp.id === employeeId);
  // menggunakan .filter karna mengambil banyak data
  const trips = businessTrips.filter(
    (trip) =>
      trip.employeeId === emp.id &&
      trip.status === "COMPLETED" && // hanya menghitung yang berstatus completed
      trip.startDate.startsWith(PERIOD),
  );

  // .reduce menjumlahkan
  const total = trips.reduce((sum, trip) => {
    const start = new Date(`${trip.startDate}T00:00:00`);
    const end = new Date(`${trip.endDate}T00:00:00`);

    // Menghitung jumlah hari termasuk tanggal awal dan akhir
    const days = calculateDays(trip.startDate, trip.endDate); // 1000 * 60 * 60 * 24 adalah total jumlah milidetik dalam 1 hari penuh (yaitu 86.400.000 milidetik) , +1 untuk hari. misal tanggal 12-10 default bakal tercacat 2 makanya di + 1 agat 12,11, dan 10 tercatat

    const allowance =
      days * trip.dailyAllowance + trip.transportCost + trip.accommodationCost;

    return sum + allowance;
  }, 0);

  return {
    employeeId: emp.id,
    totalBusinessTrip: total,
  };
}
