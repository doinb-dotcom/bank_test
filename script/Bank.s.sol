// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {Bank} from "../src/Bank.sol";

contract BankScript is Script {
    function run() public {
        vm.startBroadcast();

        Bank bank = new Bank();
        console.log("Bank deployed at:", address(bank));
        console.log("Admin:", bank.admin());

        vm.stopBroadcast();
    }
}