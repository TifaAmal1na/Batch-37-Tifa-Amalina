
// Tahap 1 Import fungsi dari payroll.js 
import {
  findEmployee,
  calculateAbsensi,
  calculateBusinessTrip,
  calculateMedical,
  calculateTaxPPH,
  generatePayroll,
  generatePayrollSummary,
} from "./payroll.js";

// 8. Menjalankan seluruh proses
async function main() {
  try {
    // Ambil data karyawan terlebih dahulu
    // Tahap 3  Mengambil data karyawan
    const employeeList = await findEmployee(); // mengambil data dari function findEmployee() di inisiasi dan disimpan dengan nama employeeList

    // Tiga proses independen dijalankan bersamaan, lebih cepat dijalankan sekaligus 
    const [attendanceResult, businessTripResult, medicalResult] =
    // Tahap 4 Menjalankan 3 perhitungan bersamaan Ketiganya tidak saling membutuhkan hasil perhitungan satu sama lain, sehingga dijalankan bersamaan menggunakan Promise.all(). Walaupun prosesnya bersamaan, urutan hasil array tetap mengikuti urutan Promise yang ditulis.
      await Promise.all([
        calculateAbsensi(employeeList),
        calculateBusinessTrip(employeeList), // jika salah satu error, maka tidak dapaat dijalankan
        calculateMedical(employeeList),
      ]);

    // PPh membutuhkan hasil perhitungan absensi
    // Tahap 5 Menghitung PPh 21
    const taxResult = await calculateTaxPPH(employeeList, attendanceResult);

    // 1. Gabungkan seluruh hasil perhitungan
    const payrollList = await generatePayroll( // Tahap 6 Menggabungkan hasil menjadi payroll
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
