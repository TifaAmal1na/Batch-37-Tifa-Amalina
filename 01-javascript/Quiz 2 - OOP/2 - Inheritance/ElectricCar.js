import Vehicle from './Vehicle.js';

// 3. Buat subclass ElectricCar extends Vehicle dengan field privat #batteryLevel (rentang valid 0..100, default 100).
export default class ElectricCar extends Vehicle {
    #batteryLevel = 100;

    constructor({brand, model, batteryLevel = 100}){
        super({brand, model});
        if (batteryLevel < 0 || batteryLevel > 100){
            throw new RangeError("Battery level harus berada direntang 0..100")
        }
        this.#batteryLevel = batteryLevel;
    }

    // 4. charge(percent) menambah level baterai dengan batas maksimum 100.
    charge(percent){
        if (percent <= 0){
            throw new RangeError('Daya habis');
        }
        
        this.#batteryLevel = Math.min(100, this.#batteryLevel + percent);
    }

    // 5. . Override info() dan toJSON() pada ElectricCar dengan memanfaatkan super.info() dan super.toJSON().
    info(){
        // return `${super.info()}`;
        return `${super.info()} | Battery: ${this.#batteryLevel} %`;
    }

    toJSON(){
        return {
            ...super.toJSON(),
            batteryLevel: this.#batteryLevel,
        };
    }
}