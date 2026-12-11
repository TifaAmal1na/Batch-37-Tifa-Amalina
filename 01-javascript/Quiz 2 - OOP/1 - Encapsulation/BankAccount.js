//1.  Buat class BankAccount dengan field privat (accountNumber, ownerName, balance).
export default class BankAccount {
  #accountNumber;
  #ownerName;
  #balance;

  constructor({ accountNumber, ownerName, balance = 0 }) {
    this.#accountNumber = accountNumber;
    this.#ownerName = ownerName;
    this.#balance = balance;
  }

  // 2. accountNumber bersifat read-only (hanya getter, tanpa setter).
  get accountNumber() {
    return this.#accountNumber;
  }

  get balance() {
    return this.#balance;
  }

  // 3. deposit(amount) harus menolak nilai serta melempar RangeError jika penarikan melebihi saldo (deposit menambah saldo)
  deposit(amount) {
    if (amount <= 0) {
      throw new RangeError("Jumlah deposit harus lebih dari 0");
    } else {
      this.#balance += amount; // menambah saldo
    }
  }

  // withdraw(amount) harus menolak nilai serta melempar RangeError jika penarikan melebihi saldo (mengurangi saldo)
  withdraw(amount) {
    if (amount <= 0) {
      throw new RangeError("Jumlah penarikan harus lebih dari 0");
    }
    if (amount > this.#balance) {
      throw new RangeError("Saldo tidak mencukupi");
    } else {
      this.#balance -= amount; // mengurangi saldo
      console.log(this.#balance);
    }
  }
  // 4. Implementasikan toJSON() untuk mengembalikan representasi plain object.
  toJSON() {
    return {
      accountNumber: this.#accountNumber,
      ownerName: this.#ownerName,
      balance: this.#balance,
    };
  }
}
