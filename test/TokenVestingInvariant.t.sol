// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "forge-std/Test.sol";
import "../src/TokenVesting.sol";
import "../src/StudyToken.sol";

contract VestingHandler is Test {

    TokenVesting public vesting;

    constructor(TokenVesting _vesting) {
    vesting = _vesting;
    }

    function advanceTime(uint256 secondsForward) public {
        secondsForward = bound (secondsForward, 1, 30 days);
        vm.warp(block.timestamp + secondsForward);
    }

    function release() public {
        if (vesting.claimableAmount() > 0) {
            vm.prank(vesting.beneficiary());
            vesting.release();
        }
    }
}

contract TokenVestingInvariantTest is Test {

    StudyToken public token;
    TokenVesting public vesting;
    VestingHandler public handler;

    function setUp() public {

        vm.warp(100);

        token = new StudyToken();
        address beneficiary = address(2);
        uint256 allocation = 1000;
        uint256 start = 100;
        uint256 cliff = 100 + 30 days;
        uint256 end = 100 + 365 days;

        vesting = new TokenVesting(
            address(token),
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        assertTrue(token.transfer(address(vesting), allocation));

        handler = new VestingHandler(vesting);

        bytes4[] memory selectors = new bytes4[](2);
        selectors[0] = VestingHandler.advanceTime.selector;
        selectors[1] = VestingHandler.release.selector;

        targetContract(address(handler));
        targetSelector(FuzzSelector(address(handler), selectors));  
    }

    function invariant_VestingAccounting() public view {

        assertLe(vesting.released(), vesting.allocation());

        assertEq(
            token.balanceOf(address(vesting)) + vesting.released(),
            vesting.allocation()
    );
    }
}