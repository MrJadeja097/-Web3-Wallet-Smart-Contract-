// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract payToThisContract {
    
    address public owner;

    mapping (address => uint256) wallet;
    mapping (address =>  string) users;
    address[] keys;
    // uint256 userCount;


    constructor() {
        owner = msg.sender;
    }

    function adduser(string memory _name) public {
        users[msg.sender] = _name;
        keys.push(msg.sender);
        // userCount++;
    }

    function showAllUsers() view public returns (string[] memory, address[] memory) {
        // address[] memory userAddresses = new address[](userCount);
        string[] memory userNames = new string[](keys.length);

        // uint256 index = 0;

        // for (uint256 i = 0; i <userCount; i++ ) 
        for (uint256 i = 0; i < keys.length ; i++ ) 
        {
            userNames[i] = users[keys[i]];
        }

        return (userNames, keys);
    }

    function addToWallet() public payable {

        require(bytes(users[msg.sender]).length > 0, "User Not Exist");
        require(msg.value >= 5 ether, 'Not Enough amount of Ethereum sent');

        wallet[msg.sender] = msg.value;
    }

    function seeAmountAvailableInWallet(address _address) public view returns (uint256) {
        return (wallet[_address] / 1e18);
    }

    function seeContractValue() public view returns (uint) {
        return address(this).balance/1e18;
    }
        
    receive() external payable {
        addToWallet();
    }
}