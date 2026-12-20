import {
  medicalClaims,
  medicalPolicy,
  employees,
  sleep,
} from "../repository/data.js";
import { PERIOD } from "../config/payroll.js";

// 4. Menghitung klaim medical dan BPJS
export async function calculateMedical(employeeId) {
  await sleep(300);

  const emp = employees.find((emp) => emp.id === employeeId);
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
}
