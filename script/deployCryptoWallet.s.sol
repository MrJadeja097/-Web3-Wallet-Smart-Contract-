// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "lib/forge-std/src/Script.sol";
import {cryptoWallet} from "../src/wallet.sol";
import {helperConfig} from "./helperConfig.s.sol";

contract deployCryptoWallet is Script {
    // uint256 public myFavNum = 7;

    function run() external returns(cryptoWallet) {

        helperConfig HelperConfig = new helperConfig();
        // address ethConfig = HelperConfig.activeNetworkConfig();

        vm.startBroadcast();
        cryptoWallet cw = new cryptoWallet(HelperConfig.activeNetworkConfig());
        vm.stopBroadcast();
        return cw;
    }
}
