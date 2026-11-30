# Smart Contract Assignment 3

นายสมาวิทย์ ธีรกุลชัยกิจ — รหัสนักศึกษา 66086480

Network: **Sepolia Testnet** · Solidity `^0.8.20`

| ข้อ | Contract | ระบบ | Contract Address (Sepolia) |
|---|---|---|---|
| 1 | [`SubscriptionSystem.sol`](./SubscriptionSystem.sol) | ระบบสมาชิกรายเดือน | `ADDRESS_1` |
| 2 | [`RentalSystem.sol`](./RentalSystem.sol) | ระบบเช่าทรัพย์สิน | `ADDRESS_2` |
| 3 | [`ProductPreOrder.sol`](./ProductPreOrder.sol) | ระบบจองสินค้า | `ADDRESS_3` |

ค่าเงินทั้งหมดใน contract ใช้หน่วย **wei** (1 ETH = 10^18 wei)

## ข้อ 1: SubscriptionSystem — ระบบสมาชิกรายเดือน

Constructor: `monthlyFee` (wei) เช่น `10000000000000000` = 0.01 ETH

| ความต้องการ | ฟังก์ชัน |
|---|---|
| เจ้าของกำหนดค่าสมาชิกรายเดือน | `setMonthlyFee(fee)` (onlyOwner) |
| ผู้ใช้ชำระค่าสมาชิกเพื่อเข้าถึงบริการ | `subscribe(months)` payable — ต้องโอน `monthlyFee × months` |
| ตรวจสอบสถานะสมาชิก | `isActive(user)`, `timeRemaining(user)`, `expiresAt(user)` |

เพิ่มเติม: `accessService()` (เข้าได้เฉพาะสมาชิกที่ยังไม่หมดอายุ), `withdraw()` ให้เจ้าของถอนเงิน
ถ้าต่ออายุก่อนหมด ระบบจะต่อเวลาจากวันหมดอายุเดิม (1 เดือน = 30 วัน)

## ข้อ 2: RentalSystem — ระบบเช่าทรัพย์สิน

Constructor: `propertyName`, `rentalFee` (wei) เช่น `"Condo Room 101", 50000000000000000`

| ความต้องการ | ฟังก์ชัน |
|---|---|
| เจ้าของตั้งค่าค่าธรรมเนียมการเช่า | `setRentalFee(fee)` (onlyOwner) |
| ผู้ใช้ชำระค่าเช่าเพื่อใช้ทรัพย์สิน | `payRent()` payable — ต้องโอนเท่ากับ `rentalFee` |
| ตรวจสอบผู้ที่ชำระเงินแล้ว | `hasPaid(user)`, `getRenters()`, `getRenterCount()`, `payments(user)` |

เพิ่มเติม: `useProperty()` (ใช้ได้เฉพาะผู้ที่จ่ายแล้ว), `withdraw()`
จ่ายซ้ำไม่ได้ และเจ้าของเช่าทรัพย์สินตัวเองไม่ได้

## ข้อ 3: ProductPreOrder — ระบบจองสินค้า

Constructor: `productName`, `pricePerUnit` (wei) เช่น `"Limited Figure", 1000000000000000`

| ความต้องการ | ฟังก์ชัน |
|---|---|
| ผู้ใช้สั่งซื้อโดยโอน ETH เข้า contract | `placeOrder(quantity)` payable — ต้องโอน `pricePerUnit × quantity` |
| เก็บข้อมูลการสั่งซื้อของผู้ซื้อ | เก็บเป็น `Order { quantity, amountPaid, orderedAt }` ต่อผู้ซื้อ |
| ผู้สั่งซื้อดูจำนวนการสั่งซื้อของตนเอง | `getMyOrderSummary()`, `getMyOrder(index)` |
| เจ้าของดูจำนวนการสั่งซื้อของผู้สั่งซื้อ | `getBuyerOrderSummary(buyer)` (onlyOwner) |
| เจ้าของดูจำนวนการสั่งซื้อทั้งหมด | `getTotalOrderSummary()` (onlyOwner) → จำนวนครั้ง, จำนวนชิ้น, จำนวนผู้ซื้อ |

เพิ่มเติม: `setPrice(price)`, `getBuyers()`, `withdraw()`

## ผลการทดสอบ (local chain)

- ข้อ 1: สมัคร 2 เดือน → `isActive = true`, เหลือ 60 วัน; ผ่านไป 61 วัน → `isActive = false`; จ่ายเงินไม่ตรง → revert
- ข้อ 2: จ่ายค่าเช่าแล้ว `hasPaid = true`, ยังไม่จ่าย `false`; จ่ายซ้ำ → revert
- ข้อ 3: ผู้ซื้อ A สั่ง 2 + 3 ชิ้น, ผู้ซื้อ B สั่ง 1 ชิ้น → ยอดรวม 3 ครั้ง / 6 ชิ้น / 2 ผู้ซื้อ; คนที่ไม่ใช่เจ้าของเรียกดูยอดรวม → revert

## วิธี Deploy

1. เปิด [Remix IDE](https://remix.ethereum.org) แล้ววางไฟล์ `.sol`
2. Compile ด้วย Solidity 0.8.20 ขึ้นไป
3. Deploy ผ่าน **Injected Provider – MetaMask** บนเครือข่าย Sepolia โดยใส่ค่า constructor ตามตัวอย่างด้านบน
4. ฟังก์ชันที่เป็น payable ให้ใส่จำนวนเงินในช่อง **VALUE** ของ Remix ก่อนกด
