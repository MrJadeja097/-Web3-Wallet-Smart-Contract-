// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract payToThisContract {
    
    address public owner;

    mapping (address => uint256) wallet;
    mapping (address =>  string) users;
    address[] keys;
    // bytes public calldataExample ;


    constructor() {
        owner = msg.sender;
    }

    function createWallet(string memory _name) public {
        require(bytes(users[msg.sender]).length == 0, "User Already Exist");
        users[msg.sender] = _name;
        wallet[msg.sender] = 0;
        keys.push(msg.sender);
    }


    ////////////////////////////////////
    /////                          /////
    /////      paybale Funcs       /////
    /////                          /////
    ////////////////////////////////////

    function addToWallet() external payable {

        require(bytes(users[msg.sender]).length > 0, "User Not Exist");
        require(wallet[msg.sender] >= 0, "User Not Exist");

        require(msg.value >= 5 ether,"Not Enough amount of Ethereum sent");

        wallet[msg.sender] = msg.value + wallet[msg.sender];
    }

    receive() external payable {
        this.addToWallet(); //If addToWallet() is public it can be written like - addToWallet() - no need for this keyword.
    }

    // fallback(bytes calldata c) external payable returns (bytes memory)  {
    //     calldataExample = c;
    //     return c;
    // }

    // If have Only msg.data then calldata is handled by nonPayable fallback. if try to send some value(Ether) to nonpayable Fallbcak will not work. Even if you have receive() payable. if there is no calldata and try to send some value(Ether) - it goes by receive not fallback (Value accepted.).
    
    // fallback(bytes calldata c) external payable returns (bytes memory)  {
    //     calldataExample = c;
    //     addToWallet();
    //     return c;
    // }


    //////////////////////////////////////////
    /////                                /////
    /////      Withdraw & Transfer       /////
    /////                                /////
    //////////////////////////////////////////

    function transfer(address _to, uint256 _value) external payable  {
        require(bytes(users[msg.sender]).length > 0, "User Not Exist");
        require(wallet[msg.sender] > _value, "Have not Enough Ether in your possesion.") ;

        wallet[msg.sender] -=  _value*1e18 ;
        wallet[_to] = _value*1e18 + wallet[_to] ;
    }
    
    
    function witdhraw(uint256 _value) external payable{
        require(bytes(users[msg.sender]).length > 0, "User Not Exist");
        require(wallet[msg.sender] > _value, "Have not Enough Ether in your possesion.") ;
        wallet[msg.sender] -=  _value*1e18 ;
        
        (bool success, ) = msg.sender.call{value : _value*1e18}("");
        require(success, "Call failed.");
    }
    
    /////////////////////////////////
    /////                       /////
    /////      View Funcs       /////
    /////                       /////
    /////////////////////////////////

    function showAllUsers() view public returns (string[] memory, address[] memory) {
        
        string[] memory userNames = new string[](keys.length);

        for (uint256 i = 0; i < keys.length ; i++ ) 
        {
            userNames[i] = users[keys[i]];
        }

        return (userNames, keys);
    }

    function myBalance() public view returns (uint256) {
        return (wallet[msg.sender] / 1e18);
    }

    function seeContractValue() public view returns (uint) {
        return address(this).balance/1e18;
    }
        
}