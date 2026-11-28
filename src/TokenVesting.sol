// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.7.0
pragma solidity ^0.8.27;

contract TokenVesting {
 
    address public immutable token;
    address public immutable beneficiary;
    uint256 public immutable allocation;
    uint256 public immutable start;
    uint256 public immutable cliff;
    uint256 public immutable end;

    error ZeroAddress();
    error ZeroAllocation();
    error InvalidSchedule();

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
}