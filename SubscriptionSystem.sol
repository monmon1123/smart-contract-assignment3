// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ข้อ 1: ระบบสมาชิกแบบสมัครสมาชิกรายเดือน (Subscription System)
/// @notice - เจ้าของกำหนดค่าสมาชิกรายเดือนได้
///         - ผู้ใช้ชำระค่าสมาชิกเพื่อเข้าถึงบริการ
///         - ตรวจสอบได้ว่าสมาชิกยังมีสถานะใช้งานอยู่หรือไม่
contract SubscriptionSystem {
    address public owner;
    uint256 public monthlyFee;                    // ค่าสมาชิกต่อเดือน (หน่วย wei)
    uint256 public constant MONTH = 30 days;      // 1 เดือน = 30 วัน

    mapping(address => uint256) public expiresAt; // วันหมดอายุสมาชิก (timestamp)

    event MonthlyFeeUpdated(uint256 oldFee, uint256 newFee);
    event Subscribed(address indexed user, uint256 months, uint256 amountPaid, uint256 expiresAt);
    event Withdrawn(address indexed to, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    constructor(uint256 _monthlyFee) {
        owner = msg.sender;
        monthlyFee = _monthlyFee;
    }

    /// @notice เจ้าของกำหนดค่าสมาชิกรายเดือน
    function setMonthlyFee(uint256 _fee) public onlyOwner {
        require(_fee > 0, "Fee must be greater than 0");
        emit MonthlyFeeUpdated(monthlyFee, _fee);
        monthlyFee = _fee;
    }

    /// @notice ผู้ใช้ชำระค่าสมาชิก (จ่ายล่วงหน้าได้หลายเดือน)
    /// @param months จำนวนเดือนที่ต้องการสมัคร
    function subscribe(uint256 months) public payable {
        require(months > 0, "Months must be greater than 0");
        require(msg.value == monthlyFee * months, "Incorrect payment amount");

        // ถ้ายังไม่หมดอายุ ให้ต่ออายุจากวันหมดอายุเดิม ถ้าหมดแล้วให้เริ่มนับจากตอนนี้
        uint256 start = expiresAt[msg.sender] > block.timestamp ? expiresAt[msg.sender] : block.timestamp;
        expiresAt[msg.sender] = start + months * MONTH;

        emit Subscribed(msg.sender, months, msg.value, expiresAt[msg.sender]);
    }

    /// @notice ตรวจสอบว่าสมาชิกยังมีสถานะใช้งานอยู่หรือไม่
    function isActive(address user) public view returns (bool) {
        return expiresAt[user] > block.timestamp;
    }

    /// @notice จำนวนวินาทีที่เหลือก่อนหมดอายุ (0 = หมดอายุแล้ว)
    function timeRemaining(address user) public view returns (uint256) {
        if (expiresAt[user] <= block.timestamp) return 0;
        return expiresAt[user] - block.timestamp;
    }

    /// @notice ตัวอย่างบริการที่เข้าได้เฉพาะสมาชิก
    function accessService() public view returns (string memory) {
        require(isActive(msg.sender), "Subscription is not active");
        return "Welcome, member! You have access to the service.";
    }

    /// @notice เจ้าของถอนเงินค่าสมาชิกที่สะสมใน contract
    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;
        require(amount > 0, "No balance to withdraw");
        (bool ok, ) = payable(owner).call{value: amount}("");
        require(ok, "Withdraw failed");
        emit Withdrawn(owner, amount);
    }
}
