import Vehicle from "./Vehicle.js";
import ElectricCar from "./ElectricCar.js";

const car = new Vehicle({
    brand: "Toyota", 
    model: "Avanza",
});

car.accelerate(60);
car.brake(80);


console.log(car.info()); // Toyota Avanza - Speed: 0 km/h
console.log(JSON.stringify(car.toJSON())); //  {"brand":"Toyota","model":"Avanza","speed":0}


const ev = new ElectricCar({
    brand:"Hyundai", 
    model: "Ioniq 5", 
    batteryLevel:70
});

ev.accelerate(80);
ev.charge(50); 
console.log(ev.info()); // Hyundai Ioniq 5 - Speed: 80 km/h | Battery: 100 %
console.log(JSON.stringify(ev.toJSON())); // {"brand":"Hyundai","model":"Ioniq 5","speed":80,"batteryLevel":100}


/*
PS C:\Users\tfaam\Documents\CODE.ID\01-javascript\Quiz 2 - OOP\2 - Inheritance> node main.js
Toyota Avanza - Speed: 0 km/h
{"brand":"Toyota","model":"Avanza","speed":0}
Hyundai Ioniq 5 - Speed: 80 km/h | Battery: 100 %
{"brand":"Hyundai","model":"Ioniq 5","speed":80,"batteryLevel":100}
PS C:\Users\tfaam\Documents\CODE.ID\01-javascript\Quiz 2 - OOP\2 - Inheritance> 
*/