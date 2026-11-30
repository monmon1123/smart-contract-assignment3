// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ข้อ 2: ระบบเช่าทรัพย์สิน (Rental System)
/// @notice - เจ้าของตั้งค่าค่าธรรมเนียมการเช่าได้
///         - ผู้ใช้ชำระค่าธรรมเนียมการเช่าเพื่อใช้ทรัพย์สิน
///         - ตรวจสอบผู้ที่ชำระเงินค่าเช่าแล้ว
contract RentalSystem {
    address public owner;
    string public propertyName;   // ชื่อทรัพย์สินที่ให้เช่า
    uint256 public rentalFee;     // ค่าธรรมเนียมการเช่า (หน่วย wei)

    struct Payment {
        bool paid;
        uint256 amount;     // จำนวนเงินที่จ่าย
        uint256 paidAt;     // เวลาที่จ่าย
    }

    mapping(address => Payment) public payments;
    address[] private renters;    // รายชื่อผู้ที่ชำระค่าเช่าแล้ว

    event RentalFeeUpdated(uint256 oldFee, uint256 newFee);
    event RentPaid(address indexed renter, uint256 amount, uint256 paidAt);
    event Withdrawn(address indexed to, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    constructor(string memory _propertyName, uint256 _rentalFee) {
        owner = msg.sender;
        propertyName = _propertyName;
        rentalFee = _rentalFee;
    }

    /// @notice เจ้าของตั้งค่าค่าธรรมเนียมการเช่า
    function setRentalFee(uint256 _fee) public onlyOwner {
        require(_fee > 0, "Fee must be greater than 0");
        emit RentalFeeUpdated(rentalFee, _fee);
        rentalFee = _fee;
    }

    /// @notice ผู้ใช้ชำระค่าธรรมเนียมการเช่า
    function payRent() public payable {
        require(msg.sender != owner, "Owner cannot rent own property");
        require(!payments[msg.sender].paid, "Already paid");
        require(msg.value == rentalFee, "Incorrect rental fee");

        payments[msg.sender] = Payment(true, msg.value, block.timestamp);
        renters.push(msg.sender);

        emit RentPaid(msg.sender, msg.value, block.timestamp);
    }

    /// @notice ตรวจสอบว่าผู้ใช้คนนี้ชำระค่าเช่าแล้วหรือยัง
    function hasPaid(address user) public view returns (bool) {
        return payments[user].paid;
    }

    /// @notice ใช้ทรัพย์สิน (เฉพาะผู้ที่ชำระค่าเช่าแล้ว)
    function useProperty() public view returns (string memory) {
        require(payments[msg.sender].paid, "Please pay the rental fee first");
        return string.concat("Access granted to: ", propertyName);
    }

    /// @notice รายชื่อผู้ที่ชำระค่าเช่าแล้วทั้งหมด
    function getRenters() public view returns (address[] memory) {
        return renters;
    }

    /// @notice จำนวนผู้ที่ชำระค่าเช่าแล้ว
    function getRenterCount() public view returns (uint256) {
        return renters.length;
    }

    /// @notice เจ้าของถอนเงินค่าเช่าที่สะสมใน contract
    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;
        require(amount > 0, "No balance to withdraw");
        (bool ok, ) = payable(owner).call{value: amount}("");
        require(ok, "Withdraw failed");
        emit Withdrawn(owner, amount);
    }
}
