// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable2Step.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";

contract NFTMarketplace is Ownable2Step, ERC721URIStorage {
    uint8 public feePercentage = 2;
    uint256 precision = 1e18;
    uint256 private _nextTokenId = 1;

    event NotifySeller();
    event NotifyBuyer();
    event NotifyOwnerAboutFees(address indexed from, uint256 amount);

    constructor() ERC721("Nazar NFT Marketplace", "NNFTM") Ownable(msg.sender) {}

    function isOwner() public view returns (bool) {
        return msg.sender == owner();
    }

    function changeFeePercent(uint8 newPercentage) external onlyOwner {
        feePercentage = newPercentage;
    }

    function getFees() public view returns (uint8) {
        return feePercentage;
    }

    function mint(string memory tokenURI) public payable {
        require(msg.value > 0, "You must pay to mint NFT");

        // Correct fee calculation
        uint256 fee = (msg.value * feePercentage) / 100;
        uint256 sellerAmount = msg.value - fee;

        // Mint NFT
        uint256 tokenId = _nextTokenId++;
        _safeMint(msg.sender, tokenId);
        _setTokenURI(tokenId, tokenURI);

        // Send fee to owner
        (bool sentFee, ) = owner().call{value: fee}("");
        require(sentFee, "Failed to send fee");

        emit NotifyOwnerAboutFees(msg.sender, fee);
    }
}
