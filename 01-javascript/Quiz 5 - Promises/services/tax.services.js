import {
  taxProfiles,
  ptkpTable,
  taxBrackets,
  sleep,
} from "../repository/data.js";

// 5. Menghitung PPh 21
export async function calculateTaxPPH(employeeList, attendanceResult) {
  await sleep(300);

  return employeeList.map((emp) => {
    const attendance = attendanceResult.find(
      // array baru dibuat attendanceResult karna menggunakan map()
      (item) => item.employeeId === emp.id,
    );
    // .find digunakan untuk cari 1 data saja
    const taxProfile = taxProfiles.find(
      (profile) => profile.employeeId === emp.id,
    );

    if (!taxProfile) {
      throw new Error(`Profil pajak ${emp.name} tidak ditemukan`);
    }

    // Penghasilan bulanan setelah potongan absensi
    const monthlyIncome = emp.salary - attendance.deduction;

    // Penghasilan tahunan
    const annualIncome = monthlyIncome * 12; // bisa di improve karna bisa aja gaji gak sama setiap bulan

    // Biaya jabatan 5%, maksimal Rp6.000.000 per tahun
    const jobExpense = Math.min(annualIncome * 0.05, 6_000_000);

    // Penghasilan kena pajak sebelum pembulatan
    const ptkp = ptkpTable[taxProfile.ptkpStatus];

    if (ptkp === undefined) {
      throw new Error(`PTKP ${taxProfile.ptkpStatus} tidak ditemukan`);
    }

    const taxableIncome = Math.max(0, annualIncome - jobExpense - ptkp);

    // Menghitung pajak berdasarkan tarif progresif
    let remainingIncome = taxableIncome;
    let previousLimit = 0;
    let annualTax = 0;

    for (const bracket of taxBrackets) {
      const taxableAtThisRate = Math.min(
        remainingIncome,
        bracket.upTo - previousLimit,
      );

      if (taxableAtThisRate <= 0) {
        break;
      }

      annualTax += taxableAtThisRate * bracket.rate;
      remainingIncome -= taxableAtThisRate;
      previousLimit = bracket.upTo;

      if (remainingIncome <= 0) {
        break;
      }
    }

    // Tanpa NPWP, pajak menjadi 20% lebih tinggi
    if (!taxProfile.hasNpwp) {
      annualTax *= 1.2;
    }

    // Mengubah pajak tahunan menjadi pajak bulanan
    const monthlyTax = annualTax / 12;

    return {
      employeeId: emp.id,
      totalPPH: monthlyTax,
    };
  });
}
