// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {StudyToken} from "../src/StudyToken.sol";
import {TokenVesting} from "../src/TokenVesting.sol";
import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";

contract Deploy is Script {
    function run() public {

        address beneficiary = vm.envAddress("BENEFICIARY");
        uint256 allocation = 1_000 * 10 ** 18;
        uint256 start = vm.envUint("VESTING_START");
        uint256 cliff = vm.envUint("VESTING_CLIFF");
        uint256 end = vm.envUint("VESTING_END");

        vm.startBroadcast();

        StudyToken token = new StudyToken();
        TokenVesting vesting = new TokenVesting(
            address(token),
            beneficiary,
            allocation,
            start,
            cliff,
            end 
            );

        require(
            token.transfer(address(vesting), allocation),
            "Token transfer failed"
        );

        vm.stopBroadcast();

        console2.log("CHAIN ID", block.chainid);
        console2.log("ADDRESS TOKEN", address(token));
        console2.log("ADDRESS VESTING", address(vesting));
        console2.log("ADDRESS BENEFICIARY", beneficiary);
        console2.log("START", start);
        console2.log("CLIFF", cliff);
        console2.log("END", end);

    }
}