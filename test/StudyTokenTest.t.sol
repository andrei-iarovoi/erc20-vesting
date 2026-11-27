// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Test} from "forge-std/Test.sol";
import {StudyToken} from "../src/StudyToken.sol";

contract StudyTokenTest is Test {

    // Test the name of the token
    function test_Name() public {
        StudyToken token = new StudyToken();
        assertEq(token.name(), "Study Token");
    } 

    // Test the symbol of the token
    function test_Symbol() public {
        StudyToken token = new StudyToken();
        assertEq(token.symbol(), "STUDY");
    }

    // Test the decimals of the token
    function test_Decimals() public {
        StudyToken token = new StudyToken();
        assertEq(token.decimals(), 18);
    }

    // Test the total supply of the token
    function test_TotalSupply_and_BalanceOf() public {
        StudyToken token = new StudyToken();
        assertEq(token.totalSupply(), 100_000 * 10 ** 18);
        assertEq(token.balanceOf(address(this)), 100_000 * 10 ** 18);
    }
}