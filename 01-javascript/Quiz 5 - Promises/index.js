// Tahap 1 Import fungsi dari payroll.js
import { findEmployee } from "./services/employee.services.js";
import { calculateAbsensi } from "./services/attendance.services.js";
import { calculateBusinessTrip } from "./services/business-trip.services.js";
import { calculateMedical } from "./services/medical.services.js";
import { calculateTaxPPH } from "./services/tax.services.js";
import {
  generatePayroll,
  generatePayrollSummary,
} from "./services/payroll.services.js";

// 8. Menjalankan seluruh proses
async function main() {
  try {
    // Ambil data karyawan terlebih dahulu
    // Tahap 3  Mengambil data karyawan
    const employeeList = await findEmployee(); // mengambil data dari function findEmployee() di inisiasi dan disimpan dengan nama employeeList

    // Tiga proses independen dijalankan bersamaan, lebih cepat dijalankan sekaligus
    const [attendanceResult, businessTripResult, medicalResult] =
      await Promise.all([
        Promise.all(employeeList.map((emp) => calculateAbsensi(emp.id))),
        Promise.all(employeeList.map((emp) => calculateBusinessTrip(emp.id))),
        Promise.all(employeeList.map((emp) => calculateMedical(emp.id))),
      ]);
    // PPh membutuhkan hasil perhitungan absensi
    // Tahap 5 Menghitung PPh 21
    const taxResult = await calculateTaxPPH(employeeList, attendanceResult);

    // 1. Gabungkan seluruh hasil perhitungan
    const payrollList = await generatePayroll(
      // Tahap 6 Menggabungkan hasil menjadi payroll
      employeeList,
      attendanceResult,
      businessTripResult, //variabel yang menampung hasil perhitungan dari fungsi
      medicalResult,
      taxResult,
    );

    // 2. Membuat ringkasan dari payrollList
    // Tahap 7 Membuat ringkasan payroll
    const payrollSummary = await generatePayrollSummary(payrollList);

    // 3. Menampilkan hasil payroll
    // Tahap 8 Menampilkan hasil
    console.log(payrollList);

    // 4. Menampilkan ringkasan payroll
    console.log(payrollSummary);
  } catch (error) {
    console.error("Gagal memproses payroll:", error.message);
  }
}

// tahap 2 Memanggil main()
main();

/*
PS C:\Users\tfaam\Documents\CODE.ID\01-javascript\Quiz 5 - Promises> node main.js
[
  {
    employeeId: 1,
    employeeName: 'Tom Hanks',
    basicSalary: 21000000,
    businessTrip: 6450000,
    medical: 1850000,
    attendanceDeduction: 0,
    bpjs: 120000,
    pph: 1731250,
    netSalary: 27448750
  },
  {
    employeeId: 2,
    employeeName: 'Winona Ryder',
    basicSalary: 15850000,
    businessTrip: 16500000,
    medical: 7500000,
    attendanceDeduction: 0,
    bpjs: 120000,
    pph: 1071250,
    netSalary: 38658750
  },
  {
    employeeId: 3,
    employeeName: 'Revalina',
    basicSalary: 9500000,
    businessTrip: 0,
    medical: 0,
    attendanceDeduction: 904761.9047619047,
    bpjs: 95000,
    pph: 183273.8095238095,
    netSalary: 8316964.285714285
  },
  {
    employeeId: 4,
    employeeName: 'Pretty',
    basicSalary: 11800000,
    businessTrip: 3200000,
    medical: 1500000,
    attendanceDeduction: 561904.7619047619,
    bpjs: 118000,
    pph: 522857.1428571429,
    netSalary: 15297238.095238095
  }
]
{
  period: '2026-11',
  totalEmployee: 4,
  totalBasicSalary: 58150000,
  totalBusinessTrip: 26150000,
  totalMedical: 10850000,
  totalAttendanceDeduction: 1466666.6666666665,
  totalBPJS: 453000,
  totalPPH: 3508630.9523809524,
  totalPayroll: 89721702.38095237
}
*/
