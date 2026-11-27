// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.7.0
pragma solidity ^0.8.27;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract StudyToken is ERC20 {
    constructor()
        ERC20("Study Token", "STUDY")
    {
        _mint(msg.sender, 100000 * 10 ** decimals());
    }
}