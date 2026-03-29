// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Bank {
    address public admin;
    
    mapping(address => uint256) public balances;
    
    struct Depositor {
        address depositor;
        uint256 amount;
    }
    
    Depositor[3] public topDepositors;
    
    event Deposit(address indexed user, uint256 amount);
    event WithdrawAll(address indexed admin, uint256 amount);
    event TopDepositorUpdated(uint256 rank, address depositor, uint256 amount);
    
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can call this function");
        _;
    }
    
    constructor() {
        admin = msg.sender;
    }
    
    function deposit() public payable virtual {
        require(msg.value > 0, "Deposit amount must be greater than zero");
        
        balances[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
        
        _updateTopDepositors(msg.sender, balances[msg.sender]);
    }
    
    function withdrawAll() public virtual {
    require(msg.sender == admin, "Only admin can withdraw");
    uint256 contractBalance = address(this).balance;
    // 使用 call 代替 transfer，更安全
    (bool success, ) = payable(admin).call{value: contractBalance}("");
    require(success, "Transfer failed");
}
    
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
    
    function getTopDepositors() public view returns (Depositor[3] memory) {
        return topDepositors;
    }
    
    function _updateTopDepositors(address _depositor, uint256 _amount) private {
        for (uint256 i = 0; i < 3; i++) {
            if (_amount > topDepositors[i].amount) {
                for (uint256 j = 2; j > i; j--) {
                    topDepositors[j] = topDepositors[j - 1];
                }
                
                topDepositors[i] = Depositor(_depositor, _amount);
                emit TopDepositorUpdated(i, _depositor, _amount);
                break;
            }
        }
    }
}