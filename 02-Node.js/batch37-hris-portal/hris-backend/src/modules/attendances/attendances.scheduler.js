const cron = require("node-cron");
const AttendanceRepository = require("./attendances.repository");

const getYesterdayDate = () => {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Asia/Jakarta",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(new Date());

  const values = Object.fromEntries(
    parts.map(({ type, value }) => [type, value]),
  );

  const yesterday = new Date(
    Date.UTC(Number(values.year), Number(values.month) - 1, Number(values.day)),
  );

  yesterday.setUTCDate(yesterday.getUTCDate() - 1);

  return yesterday.toISOString().slice(0, 10);
};

const startAttendanceScheduler = () => {
  // Berjalan setiap hari pukul 00:05 WIB. scheduler berjalan pukul 00:05 setiap Senin sampai Jumat
  cron.schedule(
    "5 0 * * 2-6",
    async () => {
      try {
        const attendanceDate = getYesterdayDate();

        const day = new Date(`${attendanceDate}T00:00:00Z`).getUTCDay();

        if (day === 0 || day === 6) {
          return;
        }

        await AttendanceRepository.createAlphaForMissingEmployees(
          attendanceDate,
        );

        console.log(`Auto Alpha berhasil diproses untuk ${attendanceDate}`);
      } catch (error) {
        console.error("Auto Alpha error:", error);
      }
    },
    {
      timezone: "Asia/Jakarta",
    },
  );
};

module.exports = startAttendanceScheduler;
