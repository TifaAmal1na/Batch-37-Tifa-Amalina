import OrderItem from "./OrderItem.js";

export default class Order {
    #items = [];
    #orderId;

    constructor({orderId}){
        this.#orderId = orderId;
    }

    addItem({productName, unitPrice, quantity}){
        const item = new OrderItem({productName, unitPrice, quantity});
        this.#items.push(item);
    }
    // menjumlahkan seluruh item.subtotal() dari array #items menggunakan .reduce(...) dengan nilai awal 0
    totalAmount(){
        return this.#items.reduce(
            (total, item) => total + item.subtotal(),
        0
        );
    }
    // mengembalikan salia=nan array memakai spread operator  (return [...this.#items];) bukan referensi asli #items supaya array internal tidak bisa dipindahkan langsung dari luar
    getItems(){
        return [...this.#items];
    }

    toJSON(){
        return {
        orderId:this.#orderId,
        // sesuai panjang array nya
        itemCount:this.#items.length,
        totalAmount:this.totalAmount(),
        items: this.#items.map((item) => item.toJSON())
        };
    }
}


