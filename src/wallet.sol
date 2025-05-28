// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// import "@openzeppelin/openzeppelin-contracts/contracts/utils/Strings.sol";
import  "@openzeppelin/contracts/utils/Strings.sol";
import {priceConverter} from "./priceConverterWallet.sol";
import {AggregatorV3Interface} from "../lib/chainlink-brownie-contracts/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

event Transfer( address indexed from, address indexed to, uint256 amount, uint256 timestamp);

contract cryptoWallet {
    address owner;
    using Strings for address;
    // using Strings for uint256;
    using priceConverter for uint256;

    mapping(address user => uint256 amount )  public wallet;
    mapping(address userAddress => string userName)  public users;
    address[] public keys;
    // bytes public calldataExample ;
    AggregatorV3Interface pricefeed;

    enum Status {
        Success,
        Failed,
        Pending
    }

    struct Transaction {
        address from;
        address to;
        uint256 amount;
        Status status;
        string detail;
        uint256 transactionTimeStamp;
    }

    Transaction[] public transactions;

    // mapping(uint256 => Transaction) public t2;

    constructor(address _pricefeed) {
        owner = msg.sender;
        pricefeed = AggregatorV3Interface(_pricefeed);
    }

    ////////////////////////////////////
    /////                          /////
    /////        Modifiers         /////
    /////                          /////
    ////////////////////////////////////

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can access this function.");
        _;
    }

    ////////////////////////////////////
    /////                          /////
    /////        Functions         /////
    /////                          /////
    ////////////////////////////////////

    function createWallet(string memory _name) public {
        require(bytes(users[msg.sender]).length == 0, "User Already Exist");
        users[msg.sender] = _name;
        wallet[msg.sender] = 0;
        keys.push(msg.sender);
    }

    function addTransaction(
        address _from,
        address _to,
        uint256 _amount,
        string memory _detail,
        Status _status
    ) internal {
        transactions.push(
            Transaction({
                from: _from,
                to: _to,
                amount: _amount,
                status: _status,
                transactionTimeStamp: block.timestamp,
                detail: _detail
            })
        );
    }

    ////////////////////////////////////
    /////                          /////
    /////      paybale Funcs       /////
    /////                          /////
    ////////////////////////////////////

    function addToWallet() public payable {
        require(bytes(users[msg.sender]).length > 0, "User Not Exist");
        // addTransaction(msg.sender, address(this), msg.value, "Have not Enough Ether in your possesion.", Status.Failed);
        require(wallet[msg.sender] >= 0, "User Not Exist");
        // require(
        //     msg.sender.balance >= msg.value,
        //     "You have not enough amount of Ether in your account to add."
        // );
        require(msg.value.getPriceOfEth(pricefeed) >= 5e18, "Not Enough amount of Ethereum sent.");
        // require(msg.value >= 5e18, "Not Enough amount of Ethereum sent.");

        wallet[msg.sender] = msg.value + wallet[msg.sender];
        // addTransaction(msg.sender, address(this), msg.value/1e18, Status.Success);
        transactions.push(
            Transaction({
                from: msg.sender,
                to: address(this),
                status: Status.Success,
                detail: "Ether added to wallet succesfully.",
                transactionTimeStamp: block.timestamp,
                amount: msg.value / 1e18
            })
        );
    }

    receive() external payable {
        addToWallet(); //If addToWallet() is public it can be written like - addToWallet() - no need for this keyword.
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

    function transfer(address _to, uint256 _value) external payable {
        require(bytes(users[msg.sender]).length > 0, "User Not Exist");
        require(bytes(users[_to]).length > 0, "User Not Exist");
        require(
            wallet[msg.sender] > _value,
            "Have not Enough Ether in your possesion."
        );
        // If required for transaction history

        uint256 receiverPreviousBalance = wallet[_to];
        // wallet[msg.sender] -= _value * 1e18; // we will change this as we  are gonna ahve the value in wei already after using the js ehters library
        wallet[msg.sender] -= _value ;
        // wallet[_to] = _value * 1e18 + wallet[_to]; // we will change this as we  are gonna ahve the value in wei already after using the js ehters library
        wallet[_to] = _value + wallet[_to];

        // if (wallet[_to] != _value * 1e18 + receiverPreviousBalance) {
        if (wallet[_to] != _value  + receiverPreviousBalance) {
            transactions.push(
                Transaction({
                    from: msg.sender,
                    to: _to,
                    status: Status.Failed,
                    detail: "Transaction Failed.",
                    transactionTimeStamp: block.timestamp,
                    amount: _value
                })
            );
            revert();
        } else {
            transactions.push(
                Transaction({
                    from: msg.sender,
                    to: _to,
                    status: Status.Success,
                    detail: "Transaction Succesful.",
                    transactionTimeStamp: block.timestamp,
                    amount: _value
                })
            );
            emit Transfer(msg.sender, _to, _value, block.timestamp);
        }
    }

    function withdraw(uint256 _value) external payable {
        require(bytes(users[msg.sender]).length > 0, "User Not Exist");
        require(
            wallet[msg.sender] >= _value,
            "Have not Enough Ether in your possesion."
        );

        // wallet[msg.sender] -= _value * 1e18;
        wallet[msg.sender] -= _value ;

        // (bool success, ) = msg.sender.call{value: _value * 1e18}("");
        (bool success, ) = msg.sender.call{value: _value }("");
        if (success == false) {
            transactions.push(
                Transaction({
                    to: msg.sender,
                    from: address(this),
                    status: Status.Failed,
                    detail: "Withdraw Falied..",
                    transactionTimeStamp: block.timestamp,
                    amount: _value
                })
            );
        }
        require(success, "Call failed.");
        transactions.push(
            Transaction({
                to: msg.sender,
                from: address(this),
                status: Status.Success,
                detail: "Withdraw Succesful.",
                transactionTimeStamp: block.timestamp,
                amount: _value
            })
        );
    }

    function withdraw() public payable onlyOwner {
        uint256 walletbalanceBeforeWithdraw = address(this).balance;

        (bool success, ) = msg.sender.call{value: address(this).balance}("");
        require(success, "Ether not Withdrawn.");

        transactions.push(
            Transaction({
                to: msg.sender,
                from: address(this),
                status: Status.Success,
                detail: "Withdraw Succesful.",
                transactionTimeStamp: block.timestamp,
                amount: walletbalanceBeforeWithdraw / 1e18
            })
        );
        for (uint256 i = 0; i < keys.length; i++) {
            wallet[keys[i]] = 0;
        }
    }

    /////////////////////////////////
    /////                       /////
    /////      View Funcs       /////
    /////                       /////
    /////////////////////////////////
    function getOwner() public view returns (address) {
        return owner;
    }

    function showAllUsers()
        public
        view
        returns (string[] memory, address[] memory)
    {
        string[] memory userNames = new string[](keys.length);

        for (uint256 i = 0; i < keys.length; i++) {
            userNames[i] = users[keys[i]];
        }

        return (userNames, keys);
    }

    function myBalance() public view returns (uint256) {
        // return (wallet[msg.sender] / 1e18);
        return (wallet[msg.sender] );  // For web use where we have ethers.patseEthere and formatUnits to take care of wei, gwei and ethers.
    }

    function seeContractValue() public view returns (uint256) {
        // return address(this).balance / 1e18;
        return address(this).balance; // For web use where we have ethers.patseEthere and formatUnits to take care of wei, gwei and ethers.
     }

    function showAllTransactions() external view returns (string[] memory) {
        // string memory fromAddress;
        string memory toAddress;
        string memory _status;
        string[] memory transactionHistory = new string[](transactions.length);

        for (uint256 i = 0; i < transactions.length; i++) {
            // fromAddress = string(abi.encodePacked(transactions[i].from));
            // toAddress = string(abi.encodePacked(transactions[i].to));

            string memory fromAddress = transactions[i].from.toHexString();

            toAddress = transactions[i].to.toHexString();

            if (transactions[i].status == Status.Success) {
                _status = "Success";
            } else if (transactions[i].status == Status.Failed) {
                _status = "failed";
            } else if (transactions[i].status == Status.Pending) {
                _status = "pending";
            }

            // transactionHistory[i] = string.concat(
            //     "From : ",
            //     fromAddress,
            //     ", To : ",
            //     toAddress,
            //     " , Amount : ",
            //     string(abi.encodePacked(transactions[i].amount)),
            //     ", Status : ",
            //     _status,
            //     ", Detail : ",
            //     transactions[i].detail
            // );

            transactionHistory[i] = string(
                abi.encodePacked(
                    "From: ",
                    fromAddress,
                    ", To: ",
                    toAddress,
                    ", Amount: ",
                    Strings.toString(transactions[i].amount),
                    ", Status: ",
                    _status,
                    ", Detail: ",
                    transactions[i].detail
                )
            );
        }
        return transactionHistory;
    }

    function getTransactions(uint256 index) external view returns (Transaction memory) {
        return transactions[index];
    }
}
