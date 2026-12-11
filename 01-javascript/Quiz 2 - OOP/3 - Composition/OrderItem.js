export default class OrderItem {
  #productName;
  #unitPrice;
  #quantity;

  constructor({ productName, unitPrice, quantity }) {
    if (unitPrice <= 0 || quantity <= 0) {
      throw new RangeError("harga/quantity tidak boleh negatif atau nol");
    }

    this.#productName = productName;
    this.#unitPrice = unitPrice;
    this.#quantity = quantity;
  }

  subtotal() {
    // menghitung dan mengembalikan total harga untuk satu baris item dengan cara mengalikan harga satuan (this.#unitPrice) dengan jumlah barang (this.#quantity).
    return this.#unitPrice * this.#quantity;
  }

  toJSON() {
    return {
      productName: this.#productName,
      unitPrice: this.#unitPrice,
      quantity: this.#quantity,
      subtotal: this.subtotal(),
    };
  }
}
