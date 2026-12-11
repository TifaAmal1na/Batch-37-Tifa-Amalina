import BankAccount from "./BankAccount.js";

const acc = new BankAccount({
  accountNumber: "ACC-1001",
  ownerName: "Kang Dian",
  balance: 1000000,
});

// Memanggil method deposit untuk menyetor uang sebesar 500.000
acc.deposit(500000);

console.log(acc.balance); // 1500000
console.log(JSON.stringify(acc.toJSON())); // {"accountNumber":"ACC-1001","ownerName":"Kang Dian","balance":1500000}

try {
  acc.withdraw(20000);
  // acc.balance=2000;
} catch (err) {
  console.log("ERROR:", err.message);
}

/*
PS C:\Users\tfaam\Documents\CODE.ID\01-javascript\Quiz 2 - OOP\1 - Encapsulation> node main.js
1500000
{"accountNumber":"ACC-1001","ownerName":"Kang Dian","balance":1500000}
ERROR: Saldo tidak mencukupi
PS C:\Users\tfaam\Documents\CODE.ID\01-javascript\Quiz 2 - OOP\1 - Encapsulation> node main.js
1500000
{"accountNumber":"ACC-1001","ownerName":"Kang Dian","balance":1500000}
1480000
*/
