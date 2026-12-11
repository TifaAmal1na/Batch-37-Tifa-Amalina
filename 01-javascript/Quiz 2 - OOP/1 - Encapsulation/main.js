import BankAccount from "./BankAccount.js";

// objek baru inisiasi 
// Mendeklarasikan variabel konstan bernama acc yang akan menyimpan referensi ke objek rekening tersebut.
// Memanggil constructor (wajib berurutan -> positional parameters (parameter berurutan / standar) milik class BankAccount untuk membuat instance objek baru.
const acc = new BankAccount("ACC-1001", "Kang Dian", 1000000);


// Memanggil method deposit untuk menyetor uang sebesar 500.000
acc.deposit(500000);

console.log(acc.balance); // 1500000
console.log(JSON.stringify(acc.toJSON())); // {"accountNumber":"ACC-1001","ownerName":"Kang Dian","balance":1500000}

try {
  acc.withdraw(200000000);
  // acc.balance=2000;
} catch (err) {
  console.log("ERROR:", err.message);
}

