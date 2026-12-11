import Order from "./Order.js";

const order = new Order({
    orderId:"ORD-001",
});

order.addItem({
    productName:"Mechanical Keyboard", 
    unitPrice:750000, 
    quantity:2,
});

order.addItem({
    productName:"Mouse Pad", 
    unitPrice:150000, 
    quantity:1,
});

const copyItems = order.getItems();
copyItems.pop(); // ga boleh ngefek ke order internal
console.log("ITEM_COUNT:", order.getItems().length);
console.log(JSON.stringify(order.toJSON()));

/*
PS C:\Users\tfaam\Documents\CODE.ID\01-javascript\Quiz 2 - OOP\3 - Composition> node main.js
ITEM_COUNT: 2
{"orderId":"ORD-001","itemCount":2,"totalAmount":1650000,"items":[{"productName":"Mechanical Keyboard","unitPrice":750000,"quantity":2,"subtotal":1500000},{"productName":"Mouse Pad","unitPrice":150000,"quantity":1,"subtotal":150000}]}
*/
