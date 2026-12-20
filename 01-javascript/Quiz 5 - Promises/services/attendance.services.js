import { attendances, employees, sleep } from "../repository/data.js";
import { PERIOD } from "../config/payroll.js";

// 2. Menghitung potongan absensi
export async function calculateAbsensi(employeeId) {
  await sleep(300);

  const emp = employees.find((emp) => emp.id === employeeId);

  if (!emp) {
    throw new Error(`Karyawan dengan ID ${employeeId} tidak ditemukan`);
  }

  const attendance = attendances.find(
    (a) => a.employeeId === employeeId && a.period === PERIOD,
  );

  if (!attendance) {
    throw new Error(`Absensi ${emp.name} tidak ditemukan`);
  }

  const totalHari =
    attendance.hadir + attendance.sakit + attendance.cuti + attendance.alpha;

  if (totalHari !== attendance.hariKerja) {
    throw new Error(`Data absensi ${emp.name} tidak valid`);
  }

  const deduction = (emp.salary / attendance.hariKerja) * attendance.alpha;

  return {
    employeeId,
    deduction,
  };
}
