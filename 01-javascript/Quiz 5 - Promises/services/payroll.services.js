import { sleep } from "../repository/data.js";

import { PERIOD } from "../config/payroll.js";

// 6. Menggabungkan seluruh hasil menjadi payroll
export async function generatePayroll(
  employeeList,
  attendanceResult, // calculateAbsensi
  businessTripResult, // calculateBusinessTrip
  medicalResult, // calculateMedical
  taxResult, // calculateTaxPPH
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

    //Tahap 6 lanjutan fungsi ini menerima semua hasil perhitungan lalu mencari data berdasarkan employeeId. Kemudian menghitung. Hasilnya berupa data payroll setiap karyawan yang berisi gaji pokok, tunjangan, potongan, dan gaji bersih.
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
export async function generatePayrollSummary(payrollList) {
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
