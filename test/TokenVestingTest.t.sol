// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Test} from "forge-std/Test.sol";
import {TokenVesting} from "../src/TokenVesting.sol";
import {StudyToken} from "../src/StudyToken.sol";

contract TokenVestingTest is Test {
    TokenVesting public tokenVesting;
    StudyToken public studyToken;

    function test_Constructor() public {

        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 1_000;
        uint256 start = 100;
        uint256 cliff = 200;
        uint256 end = 300;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        assertEq(tokenVesting.token(), token);
        assertEq(tokenVesting.beneficiary(), beneficiary);
        assertEq(tokenVesting.allocation(), allocation);
        assertEq(tokenVesting.start(), start);
        assertEq(tokenVesting.cliff(), cliff);
        assertEq(tokenVesting.end(), end);
    }

    function test_RevertWhen_TokenIsZero() public {

        address token = address(0);
        address beneficiary = address(2);
        uint256 allocation = 1_000;
        uint256 start = 100;
        uint256 cliff = 200;
        uint256 end = 300;

        vm.expectRevert(TokenVesting.ZeroAddress.selector);

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );
    }

    function test_RevertWhen_BeneficiaryIsZero() public {

        address token = address(1);
        address beneficiary = address(0);
        uint256 allocation = 1_000;
        uint256 start = 100;
        uint256 cliff = 200;
        uint256 end = 300;

        vm.expectRevert(TokenVesting.ZeroAddress.selector);

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );
    }

    function test_RevertWhen_AllocationIsZero() public {

        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 0;
        uint256 start = 100;
        uint256 cliff = 200;
        uint256 end = 300;

        vm.expectRevert(TokenVesting.ZeroAllocation.selector);

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );
    }

    function test_RevertWhen_StartMoreThanCliff() public {
        
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 1_000;
        uint256 start = 300;
        uint256 cliff = 200;
        uint256 end = 400;

        vm.expectRevert(TokenVesting.InvalidSchedule.selector);

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );
    }
    
    function test_RevertWhen_CliffEqualsEnd() public {
        
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 1_000;
        uint256 start = 100;
        uint256 cliff = 300;
        uint256 end = 300;

        vm.expectRevert(TokenVesting.InvalidSchedule.selector);

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );
    }

    function test_RevertWhen_CliffMoreThanEnd() public {
        
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 1_000;
        uint256 start = 100;
        uint256 cliff = 400;
        uint256 end = 300;

        vm.expectRevert(TokenVesting.InvalidSchedule.selector);

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );
    }

    function test_ConstructorWhenStartEqualsCliff() public {
        
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 1_000;
        uint256 start = 200;
        uint256 cliff = 200;
        uint256 end = 300;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );
        assertEq(tokenVesting.start(), start);
        assertEq(tokenVesting.cliff(), cliff);
        assertEq(tokenVesting.end(), end);
    }

    function test_VestedAmountAtMidpoint() public {
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        assertEq(tokenVesting.vestedAmount(150), 50);
        assertEq(tokenVesting.vestedAmount(175), 75);
    }

    function test_VestedAmountAroundCliff() public {
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        assertEq(tokenVesting.vestedAmount(139), 0);
        assertEq(tokenVesting.vestedAmount(140), 40);
    }

    function test_VestedAmountAfterEnd() public {
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        assertEq(tokenVesting.vestedAmount(200), 100);
        assertEq(tokenVesting.vestedAmount(250), 100);
    }

    function test_VestedAmountRoundsDown() public {
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 10;
        uint256 start = 100;
        uint256 cliff = 100;
        uint256 end = 103;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        // 10 * 1 / 3 = 3.333..., should round down to 3
        assertEq(tokenVesting.vestedAmount(101), 3);
    }

    function test_ClaimableAmount() public {

        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        vm.warp(150);
        assertEq(tokenVesting.claimableAmount(), 50);
    }

    function test_RevertWhen_CallerIsNotBeneficiary() public {
        
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        vm.expectRevert(TokenVesting.Unauthorized.selector);
        tokenVesting.release();

    }

    function test_RevertWhen_NothingToRelease() public {
        
        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        vm.warp(130);
        vm.prank(beneficiary);
        vm.expectRevert(TokenVesting.NothingToRelease.selector);
        tokenVesting.release();
    }

    function test_RevertWhen_InsufficientFunding() public {
        
        studyToken = new StudyToken();

        address token = address(studyToken);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        vm.warp(150);
        vm.prank(beneficiary);
        vm.expectRevert(TokenVesting.InsufficientFunding.selector);
        tokenVesting.release();
    }

    function test_RevertWhen_PartiallyFunded() public {
            
        studyToken = new StudyToken();

        address token = address(studyToken);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        assertTrue(studyToken.transfer(address(tokenVesting), 99));
        vm.warp(150);
        vm.prank(beneficiary);
        vm.expectRevert(TokenVesting.InsufficientFunding.selector);
        tokenVesting.release();
    }

    function test_SuccessfulRelease() public {
            
        studyToken = new StudyToken();

        address token = address(studyToken);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );
        assertTrue(studyToken.transfer(address(tokenVesting), 100));
        vm.warp(150);
        vm.expectEmit(true, false, false, true, address(tokenVesting));
        emit TokenVesting.TokensReleased(beneficiary, 50);
        vm.prank(beneficiary);
        tokenVesting.release();
        assertEq(tokenVesting.released(), 50);
        assertEq(studyToken.balanceOf(beneficiary), 50);
        assertEq(studyToken.balanceOf(address(tokenVesting)), 50);
    }

    function test_ReleaseAtDifferentMoments() public {

        studyToken = new StudyToken();

        address token = address(studyToken);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        assertTrue(studyToken.transfer(address(tokenVesting), 100));

        // Первая выдача
        vm.warp(150);

        vm.expectEmit(true, false, false, true, address(tokenVesting));
        emit TokenVesting.TokensReleased(beneficiary, 50);

        vm.prank(beneficiary);
        tokenVesting.release();

        assertEq(tokenVesting.released(), 50);
        assertEq(studyToken.balanceOf(beneficiary), 50);
        assertEq(studyToken.balanceOf(address(tokenVesting)), 50);
        assertEq(tokenVesting.claimableAmount(), 0);

        // Вторая выдача
        vm.warp(175);

        assertEq(tokenVesting.claimableAmount(), 25);

        vm.expectEmit(true, false, false, true, address(tokenVesting));
        emit TokenVesting.TokensReleased(beneficiary, 25);

        vm.prank(beneficiary);
        tokenVesting.release();

        assertEq(tokenVesting.released(), 75);
        assertEq(studyToken.balanceOf(beneficiary), 75);
        assertEq(studyToken.balanceOf(address(tokenVesting)), 25);
        assertEq(tokenVesting.claimableAmount(), 0);

        // Повторный вызов в тот же момент
        vm.prank(beneficiary);
        vm.expectRevert(TokenVesting.NothingToRelease.selector);
        tokenVesting.release();
    }

    function test_TransferDoesNotIncreaseTheAllocation() public {
        studyToken = new StudyToken();

        address token = address(studyToken);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            token,
            beneficiary,
            allocation,
            start,
            cliff,
            end
        );

        assertTrue(studyToken.transfer(address(tokenVesting), 120));

        vm.warp(200);

        vm.expectEmit (true, false, false, true, address(tokenVesting));
        emit TokenVesting.TokensReleased(beneficiary, 100);
        
        vm.prank(beneficiary);
        tokenVesting.release();

        assertEq(tokenVesting.released(), 100);
        assertEq(studyToken.balanceOf(beneficiary), 100); 
        assertEq(studyToken.balanceOf(address(tokenVesting)), 20);
    }

    function testFuzz_VestedAmountIsMonotonicAndBounded(
        uint256 time1,
        uint256 time2
    ) public {

        address token = address(1);
        address beneficiary = address(2);
        uint256 allocation = 100;
        uint256 start = 100;
        uint256 cliff = 140;
        uint256 end = 200;

        tokenVesting = new TokenVesting(
            address(token),
            address(beneficiary),
            allocation,
            start,
            cliff,
            end
        );

        time1 = bound(time1, 0, 300);
        time2 = bound(time2, time1, 300);

        uint256 amount1 = tokenVesting.vestedAmount(time1);
        uint256 amount2 = tokenVesting.vestedAmount(time2);

        assertLe(amount1, amount2);
        assertLe(amount2, allocation);

    }
}