// 1. Buat class Vehicle dengan atribut brand, model, dan speed (nilai awal 0).
export default class Vehicle {
  constructor({ brand, model, speed = 0 }) {
    this.brand = brand;
    this.model = model;
    this.speed = speed;
  }
  // 2. accelerate(delta) menambah kecepatan (delta > 0),
  accelerate(delta) {
    if (delta > 0) {
      this.speed += delta;
    } else {
      throw new RangeError("kecepatan tidak boleh 0 atau kurang");
    }
  }
  // dan brake(delta) mengurangi kecepatan dengan batas minimum 0 (tidak boleh negatif).
  brake(delta) {
    if (delta <= 0) {
      throw new RangeError("kecepatan yang dikurangi harus lebih dari 0");
    } else {
      //  this.speed -= delta;
      this.speed = Math.max(0, this.speed - delta);
    }
  }
  info() {
    return `${this.brand} ${this.model} - Speed: ${this.speed} km/h`;
  }
  toJSON() {
    return {
      brand: this.brand,
      model: this.model,
      speed: this.speed,
    };
  }
}
