// SPDX-License-Identifier:MIT
pragma solidity ^0.8.18;

import {Test, console} from "../lib/forge-std/src/Test.sol";
// import {Script} from "../lib/forge-std/src/Script.sol";
import {cryptoWallet} from "../src/wallet.sol";
import {deployCryptoWallet} from "../script/deployCryptoWallet.s.sol";

contract testCryptoWallet is Test {
    // contract testCryptoWallet is Test, Script {
    cryptoWallet cw;
    deployCryptoWallet dcw;

    address USER = makeAddr("Yashrajsinh");
    address USER2 = makeAddr("Uday");

    uint256 constant SEND_AMOUNT = 7e18;

    function setUp() external {
        // cw = new cryptoWallet();
        dcw = new deployCryptoWallet();
        cw = dcw.run();
        vm.deal(USER, 10 ether);
        vm.deal(USER2, 10 ether);
    }

    function testOwnerIsMessageSender() external {
        // assertEq(cw.getOwner(), address(this));
        // Here after we setup that out test contract will call the deploy contract, and deploy contract will deploy the main src contract, the user is gonna be the main message.sender, not the address(this) as no longer this test contract is deploying thr main src contract.
        assertEq(cw.getOwner(), msg.sender); // This fails because msg.sender is Us who are deploying the test contract, and then test contract is deploying the main src contract. So, for main src contract owner is gonna be this test contract address, Not Us who are only deploying the test contract.
    }

    function testAddCryptoWithOutCreateWallet() public {
        vm.expectRevert();
        cw.addToWallet{value: 1e18}();
    }

    function testUserCanCreateWallet() external {
        vm.prank(USER);
        cw.createWallet("Yashrajsinh");
        assertEq(cw.users(USER), "Yashrajsinh");
        assertEq(cw.wallet(USER), 0);
    }

    function testAmountAddedToWalletAfterCreation() external {
        vm.prank(USER);
        cw.createWallet("Yashrajsinh");

        vm.prank(USER);
        // cw.addToWallet{value: 7e18}(); // Insted of this magic number we gonna use the constants to increase readability and having no confusion to uthers while reading code.
        cw.addToWallet{value: SEND_AMOUNT}();

        assertEq(cw.wallet(USER), 7e18);

        assertEq(cw.seeContractValue(), 7); //SEND_AMOUNT was 7e18 so here we have written 7.  // CHECKED THE BALANCE OF CNOTRACT, ONE MORE FUNCTION CAN BE MADE HERE FOR THIS ONE LINE ONLY.

        vm.prank(USER);
        assertEq(cw.myBalance(), 7); //SEND_AMOUNT was 7e18 so here we have written 7. // CHECKED THE BALANCE OF USERS-WALLET, ONE MORE FUNCTION CAN BE MADE HERE FOR THIS ONE LINE ONLY.

        // vm.prank(USER);
        // assertEq(cw.transactions[0].from, USER);
        // assertEq(cw.transactions[0].to, cw);
        // assertEq(cw.transactions[0].to, cw);
    }

    function testTransfer() public {
        // We need to do all the things from starting like adding Yashrajsinh to wallet as the contract will not gonna save the upper or any function tasks done.
        // In every New function all the transaction/actions should be done from the begginig.
        vm.prank(USER);
        cw.createWallet("Yashrajsinh");

        vm.prank(USER);
        cw.addToWallet{value: SEND_AMOUNT}();
        assertEq(cw.wallet(USER), SEND_AMOUNT);

        vm.prank(USER2);
        cw.createWallet("Uday");

        vm.prank(USER);
        cw.transfer(USER2, 3); // As we have sended amount(7 Ether) from Yashrajsih(USER) to wallet , we gonna send a portion of amount to Uday(USER2);

        vm.prank(USER);
        assertEq(cw.myBalance(), 7 - 3);

        vm.prank(USER2);
        assertEq(cw.myBalance(), 0 + 3);

        assertEq(cw.seeContractValue(), 7 );
    }

    function testWithdrawByUser() external {
        vm.prank(USER);
        cw.createWallet("Yashrajsinh");

        vm.prank(USER);
        cw.addToWallet{value: SEND_AMOUNT}();
        assertEq(cw.wallet(USER), SEND_AMOUNT);

        vm.prank(USER);
        cw.withdraw(3);

        vm.prank(USER);
        assertEq(cw.myBalance(), 7 - 3);
    }

    function testUserCanNotWithdrawWholeContractValue() external {
        vm.prank(USER);
        cw.createWallet("Yashrajsinh");

        vm.prank(USER);
        cw.addToWallet{value: SEND_AMOUNT}();
        assertEq(cw.wallet(USER), SEND_AMOUNT);

        vm.expectRevert();
        vm.prank(USER);
        cw.withdraw();
    }

    function testOwnerCanTakeWholeContractvalue() external {
        vm.prank(USER);
        cw.createWallet("Yashrajsinh");

        vm.prank(msg.sender);
        cw.withdraw();

        vm.prank(USER);
        assertEq(cw.wallet(USER), 0);
    }

    function testAllAddressesOfUsersAddedTokeys() external {
        vm.prank(USER);
        cw.createWallet("Yashrajsinh");

        assertEq(cw.keys(0), USER);
    }

    function testTrasavtionArrayGetUpdated() external {
        vm.prank(USER);
        cw.createWallet("Yashrajsinh");

        vm.prank(USER);
        cw.addToWallet{value: SEND_AMOUNT}();
        assertEq(cw.wallet(USER), SEND_AMOUNT);

        assertEq(cw.getTransactions(0).from, USER);
    }

}
