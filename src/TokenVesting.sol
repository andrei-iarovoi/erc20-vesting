// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.7.0
pragma solidity ^0.8.27;

import {Math} from "lib/openzeppelin-contracts/contracts/utils/math/Math.sol";
import {IERC20} from "lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "lib/openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol";

contract TokenVesting {

    using SafeERC20 for IERC20;

    address public immutable token;
    address public immutable beneficiary;
    uint256 public immutable allocation;
    uint256 public immutable start;
    uint256 public immutable cliff;
    uint256 public immutable end;
    uint256 public released;

    error ZeroAddress();
    error ZeroAllocation();
    error InvalidSchedule();
    error Unauthorized();
    error NothingToRelease();
    error InsufficientFunding();

    event TokensReleased(address indexed beneficiary, uint256 amount);

    constructor (
        address _token,
        address _beneficiary,
        uint256 _allocation,
        uint256 _start,
        uint256 _cliff,
        uint256 _end
    ) {
        if (_token == address(0)) {
            revert ZeroAddress();
        }

        if (_beneficiary == address(0)) {
            revert ZeroAddress();
        }

        if (_allocation == 0) {
            revert ZeroAllocation();
        }

        if (_start > _cliff || _cliff >= _end) {
            revert InvalidSchedule();
        }

        token = _token;
        beneficiary = _beneficiary;
        allocation = _allocation;
        start = _start;
        cliff = _cliff;
        end = _end;
    }

    function vestedAmount(uint256 timestamp) public view returns (uint256) {
        if (timestamp < cliff) {
            return 0;
        } else if (timestamp >= end) {
            return allocation;
        } else {
            uint256 elapsedTime = timestamp - start;
            uint256 totalVestingTime = end - start;
            return Math.mulDiv(allocation, elapsedTime, totalVestingTime);
        }
    }

    function claimableAmount() public view returns (uint256) {
        return vestedAmount(block.timestamp) - released;
    }

    function release() public {

        if(msg.sender != beneficiary) {
            revert Unauthorized();
        }

        uint256 amount = claimableAmount();

        if (amount == 0) {
            revert NothingToRelease();
        }

        uint256 balance = IERC20(token).balanceOf(address(this));
        uint256 allocationRelease = allocation - released;

        if (balance < allocationRelease) {
            revert InsufficientFunding();
        }

        released += amount;
        IERC20(token).safeTransfer(beneficiary, amount);
        emit TokensReleased(beneficiary, amount);
    }
}