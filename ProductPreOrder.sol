// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ข้อ 3: ระบบจองสินค้า (Product Pre-Order)
/// @notice - ผู้ใช้สั่งซื้อสินค้าโดยโอน ETH เข้า contract
///         - เก็บข้อมูลการสั่งซื้อของผู้ซื้อ
///         - ผู้สั่งซื้อดูจำนวนการสั่งซื้อของตนเองได้
///         - เจ้าของดูจำนวนการสั่งซื้อของผู้สั่งซื้อแต่ละคนได้
///         - เจ้าของดูจำนวนการสั่งซื้อทั้งหมดได้
contract ProductPreOrder {
    address public owner;
    string public productName;
    uint256 public pricePerUnit;   // ราคาต่อชิ้น (หน่วย wei)

    struct Order {
        uint256 quantity;    // จำนวนชิ้นที่สั่ง
        uint256 amountPaid;  // จำนวน ETH ที่จ่าย (wei)
        uint256 orderedAt;   // เวลาที่สั่ง
    }

    mapping(address => Order[]) private ordersByBuyer;   // ประวัติการสั่งซื้อของผู้ซื้อแต่ละคน
    mapping(address => uint256) private quantityByBuyer; // จำนวนชิ้นรวมของผู้ซื้อแต่ละคน
    address[] private buyers;                            // รายชื่อผู้ซื้อ (ไม่ซ้ำ)

    uint256 public totalOrders;    // จำนวนครั้งที่สั่งซื้อทั้งหมด
    uint256 private totalQuantity; // จำนวนชิ้นที่ถูกสั่งทั้งหมด

    event PriceUpdated(uint256 oldPrice, uint256 newPrice);
    event Ordered(address indexed buyer, uint256 quantity, uint256 amountPaid, uint256 orderedAt);
    event Withdrawn(address indexed to, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    constructor(string memory _productName, uint256 _pricePerUnit) {
        owner = msg.sender;
        productName = _productName;
        pricePerUnit = _pricePerUnit;
    }

    /// @notice เจ้าของตั้งราคาสินค้าต่อชิ้น
    function setPrice(uint256 _price) public onlyOwner {
        require(_price > 0, "Price must be greater than 0");
        emit PriceUpdated(pricePerUnit, _price);
        pricePerUnit = _price;
    }

    /// @notice ผู้ใช้สั่งซื้อสินค้าโดยโอน ETH เข้า contract
    /// @param quantity จำนวนชิ้นที่ต้องการสั่ง
    function placeOrder(uint256 quantity) public payable {
        require(quantity > 0, "Quantity must be greater than 0");
        require(msg.value == pricePerUnit * quantity, "Incorrect ETH amount");

        if (ordersByBuyer[msg.sender].length == 0) {
            buyers.push(msg.sender);
        }

        ordersByBuyer[msg.sender].push(Order(quantity, msg.value, block.timestamp));
        quantityByBuyer[msg.sender] += quantity;
        totalOrders += 1;
        totalQuantity += quantity;

        emit Ordered(msg.sender, quantity, msg.value, block.timestamp);
    }

    // ---------- สำหรับผู้สั่งซื้อ ----------

    /// @notice ผู้สั่งซื้อดูจำนวนการสั่งซื้อของตนเอง
    /// @return orderCount จำนวนครั้งที่สั่ง, quantity จำนวนชิ้นรวม
    function getMyOrderSummary() public view returns (uint256 orderCount, uint256 quantity) {
        return (ordersByBuyer[msg.sender].length, quantityByBuyer[msg.sender]);
    }

    /// @notice ผู้สั่งซื้อดูรายละเอียดคำสั่งซื้อของตนเองทีละรายการ
    function getMyOrder(uint256 index)
        public
        view
        returns (uint256 quantity, uint256 amountPaid, uint256 orderedAt)
    {
        require(index < ordersByBuyer[msg.sender].length, "Order not found");
        Order storage o = ordersByBuyer[msg.sender][index];
        return (o.quantity, o.amountPaid, o.orderedAt);
    }

    // ---------- สำหรับเจ้าของ ----------

    /// @notice เจ้าของดูจำนวนการสั่งซื้อของผู้สั่งซื้อคนหนึ่ง
    function getBuyerOrderSummary(address buyer)
        public
        view
        onlyOwner
        returns (uint256 orderCount, uint256 quantity)
    {
        return (ordersByBuyer[buyer].length, quantityByBuyer[buyer]);
    }

    /// @notice เจ้าของดูจำนวนการสั่งซื้อทั้งหมด
    /// @return orderCount จำนวนครั้งที่สั่งทั้งหมด, quantity จำนวนชิ้นทั้งหมด, buyerCount จำนวนผู้ซื้อ
    function getTotalOrderSummary()
        public
        view
        onlyOwner
        returns (uint256 orderCount, uint256 quantity, uint256 buyerCount)
    {
        return (totalOrders, totalQuantity, buyers.length);
    }

    /// @notice เจ้าของดูรายชื่อผู้สั่งซื้อทั้งหมด
    function getBuyers() public view onlyOwner returns (address[] memory) {
        return buyers;
    }

    /// @notice เจ้าของถอน ETH ที่ได้จากการสั่งซื้อ
    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;
        require(amount > 0, "No balance to withdraw");
        (bool ok, ) = payable(owner).call{value: amount}("");
        require(ok, "Withdraw failed");
        emit Withdrawn(owner, amount);
    }
}
