// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import "forge-std/Script.sol";
import "../src/wallet.sol";

contract deployCryptoWallet is Script {
    // uint256 public myFavNum = 7;

    function run() external returns(cryptoWallet) {
        vm.startBroadcast();
        cryptoWallet cw = new cryptoWallet();
        vm.stopBroadcast();
        return cw;
    }
}
