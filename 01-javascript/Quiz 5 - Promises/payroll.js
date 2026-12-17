import {
  employees,
  attendances,
  businessTrips,
  medicalClaims,
  medicalPolicy,
  taxProfiles,
  ptkpTable,
  taxBrackets,
  sleep,
} from "./data.js";

const PERIOD = "2026-11";

// 1. Mengambil data karyawan
async function findEmployee() {
  await sleep(300);

  return employees;
}

// 2. Menghitung potongan absensi
async function calculateAbsensi(employeeList) {
  await sleep(300);

  return employeeList.map((emp) => {
    const attendance = attendances.find(
      (a) => a.employeeId === emp.id && a.period === PERIOD,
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
      employeeId: emp.id,
      deduction,
    };
  });
}

// 3. Menghitung tunjangan perjalanan dinas
async function calculateBusinessTrip(employeeList) {
  await sleep(300);

  return employeeList.map((emp) => {
    // filter karna mengambil banyak data 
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
      const days = Math.floor((end - start) / (1000 * 60 * 60 * 24)) + 1;

      const allowance =
        days * trip.dailyAllowance +
        trip.transportCost +
        trip.accommodationCost;

      return sum + allowance;
    }, 0);

    return {
      employeeId: emp.id,
      totalBusinessTrip: total,
    };
  });
}

// 4. Menghitung klaim medical dan BPJS
async function calculateMedical(employeeList) {
  await sleep(300);

  return employeeList.map((emp) => {
    const claims = medicalClaims.filter(
      (claim) =>
        claim.employeeId === emp.id &&
        claim.status === "APPROVED" &&
        claim.claimDate.startsWith(PERIOD),
    );

    const totalMedical = claims.reduce((sum, claim) => {
      const cap = medicalPolicy.caps[claim.type];

      if (cap === undefined) {
        return sum;
      }

      // Nilai klaim tidak boleh melebihi plafon jenis klaim
      return sum + Math.min(claim.amount, cap);
    }, 0);

    // BPJS 1% dari gaji, maksimal berdasarkan Rp12.000.000
    const bpjsBase = Math.min(emp.salary, medicalPolicy.bpjsKesehatanMaxBase);

    const bpjs = bpjsBase * medicalPolicy.bpjsKesehatanRate;

    return {
      employeeId: emp.id,
      totalMedical,
      bpjs,
    };
  });
}

// 5. Menghitung PPh 21
async function calculateTaxPPH(employeeList, attendanceResult) {
  await sleep(300);

  return employeeList.map((emp) => {
    const attendance = attendanceResult.find(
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

// 6. Menggabungkan seluruh hasil menjadi payroll
async function generatePayroll(
  employeeList,
  attendanceResult,
  businessTripResult,
  medicalResult,
  taxResult,
) {
  await sleep(300);

  return employeeList.map((emp) => {
    const attendance = attendanceResult.find(
      (item) => item.employeeId === emp.id,
    );

    const businessTrip = businessTripResult.find(
      (item) => item.employeeId === emp.id,
    );

    const medical = medicalResult.find((item) => item.employeeId === emp.id);

    const tax = taxResult.find((item) => item.employeeId === emp.id);

    const totalPayroll =
      emp.salary +
      businessTrip.totalBusinessTrip +
      medical.totalMedical -
      attendance.deduction -
      medical.bpjs -
      tax.totalPPH;

    return {
      employeeId: emp.id,
      employeeName: emp.name,
      basicSalary: emp.salary,
      businessTrip: businessTrip.totalBusinessTrip,
      medical: medical.totalMedical,
      attendanceDeduction: attendance.deduction,
      bpjs: medical.bpjs,
      pph: tax.totalPPH,
      netSalary: totalPayroll,
    };
  });
}

// 7. Membuat ringkasan payroll
async function generatePayrollSummary(payrollList) {
  await sleep(300);

  const summary = payrollList.reduce(
    (result, payroll) => {
      result.totalBasicSalary += payroll.basicSalary;
      result.totalBusinessTrip += payroll.businessTrip;
      result.totalMedical += payroll.medical;
      result.totalAttendanceDeduction += payroll.attendanceDeduction;
      result.totalBPJS += payroll.bpjs;
      result.totalPPH += payroll.pph;
      result.totalPayroll += payroll.netSalary;

      return result;
    },
    {
      period: PERIOD,
      totalEmployee: payrollList.length,
      totalBasicSalary: 0,
      totalBusinessTrip: 0,
      totalMedical: 0,
      totalAttendanceDeduction: 0,
      totalBPJS: 0,
      totalPPH: 0,
      totalPayroll: 0,
    },
  );

  return summary;
}

// 8. Menjalankan seluruh proses
async function main() {
  try {
    // Ambil data karyawan terlebih dahulu
    const employeeList = await findEmployee();

    // Tiga proses independen dijalankan bersamaan
    const [attendanceResult, businessTripResult, medicalResult] =
      await Promise.all([
        calculateAbsensi(employeeList),
        calculateBusinessTrip(employeeList),
        calculateMedical(employeeList),
      ]);

    // PPh membutuhkan hasil perhitungan absensi
    const taxResult = await calculateTaxPPH(employeeList, attendanceResult);

    // Gabungkan seluruh hasil perhitungan
    const payrollList = await generatePayroll(
      employeeList,
      attendanceResult,
      businessTripResult,
      medicalResult,
      taxResult,
    );

    // Buat ringkasan payroll
    const payrollSummary = await generatePayrollSummary(payrollList);

    console.log(payrollList);

    console.log(payrollSummary);
  } catch (error) {
    console.error("Gagal memproses payroll:", error.message);
  }
}

main();
