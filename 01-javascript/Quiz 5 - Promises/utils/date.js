export function calculateDays(startDate, endDate) {
    return (Math.floor((new Date(endDate) - new Date(startDate)) / (1000 * 60 * 60 * 24)) + 1);
}