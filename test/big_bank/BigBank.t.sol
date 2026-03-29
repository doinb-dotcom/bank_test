// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Test.sol";
import "../../src/big_bank/BigBank.sol";
import "../../src/big_bank/Admin.sol";

contract BigBankTest is Test {
    BigBank public bank;
    Admin public adminContract;
    
    address user1 = address(0x1);
    address user2 = address(0x2);

    function setUp() public {
        bank = new BigBank();
        adminContract = new Admin();
        
        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
    }

    function testDepositAboveMinimum() public {
        vm.prank(user1);
        bank.deposit{value: 0.002 ether}();
        assertEq(bank.balances(user1), 0.002 ether);
    }

    function test_RevertIf_DepositBelowMinimum() public {
        vm.prank(user1);
        vm.expectRevert("Deposit must be > 0.001 ether");
        bank.deposit{value: 0.001 ether}(); // Should fail since require > 0.001
    }

    function testTransferAdminAndWithdraw() public {
        // User1 deposits
        vm.prank(user1);
        bank.deposit{value: 1 ether}();
        
        // Transfer admin to Admin contract
        bank.transferAdmin(address(adminContract));
        assertEq(bank.admin(), address(adminContract));

        // Admin contract owner calls adminWithdraw
        adminContract.adminWithdraw(bank);

        // Check if Admin contract received the funds
        assertEq(address(adminContract).balance, 1 ether);
    }
}
