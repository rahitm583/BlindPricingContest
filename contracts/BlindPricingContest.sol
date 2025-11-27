// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {
    FHE,
    euint16,
    ebool,
    externalEuint16
} from "@fhevm/solidity/lib/FHE.sol";

import { ZamaEthereumConfig } from "@fhevm/solidity/config/ZamaConfig.sol";

/**
 * @title BlindPricingContest
 * @notice Fully encrypted bidding contest under Zama FHEVM.
 *         Sellers submit encrypted prices, contract selects best encrypted bid (lowest).
 *         The bestBid remains encrypted; winner decrypts via Relayer SDK off-chain.
 */
contract BlindPricingContest is ZamaEthereumConfig {
    // ---------------- Ownable ----------------
    address public owner;

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "zero owner");
        owner = newOwner;
    }

    // ---------------- Contest Data ----------------

    struct Contest {
        bool exists;
        bool closed;
        uint256 minParticipants;
        uint256 participantCount;
        mapping(address => euint16) bids;      // encrypted bids
        mapping(address => bool) hasSubmitted; // participation flag
        address[] participants;
        euint16 eBestBid;                      // encrypted best bid
        bool bestBidChosen;
    }

    mapping(uint256 => Contest) private contests;

    // ---------------- Events ----------------
    event ContestCreated(uint256 indexed contestId, uint256 minParticipants);
    event BidSubmitted(uint256 indexed contestId, address indexed seller, bytes32 bidHandle);
    event ContestClosed(uint256 indexed contestId, bytes32 bestBidHandle);

    // ---------------- Contest Management ----------------

    function createContest(uint256 contestId, uint256 minParticipants) external onlyOwner {
        require(!contests[contestId].exists, "Contest already exists");
        require(minParticipants > 0, "minParticipants=0");

        Contest storage C = contests[contestId];
        C.exists = true;
        C.closed = false;
        C.minParticipants = minParticipants;

        emit ContestCreated(contestId, minParticipants);
    }

    function getContestMeta(uint256 contestId)
        external
        view
        returns (bool exists, bool closed, uint256 minParticipants, uint256 participantCount, bool bestBidChosen)
    {
        Contest storage C = contests[contestId];
        return (C.exists, C.closed, C.minParticipants, C.participantCount, C.bestBidChosen);
    }

    // ---------------- Bid Submission ----------------

    function submitBid(
        uint256 contestId,
        externalEuint16 encBid,
        bytes calldata proof
    ) external {
        Contest storage C = contests[contestId];
        require(C.exists, "Contest not found");
        require(!C.closed, "Contest closed");
        require(!C.hasSubmitted[msg.sender], "Already submitted");

        euint16 eBid = FHE.fromExternal(encBid, proof);
        FHE.allowThis(eBid);
        FHE.allow(eBid, msg.sender);

        C.bids[msg.sender] = eBid;
        C.participants.push(msg.sender);
        C.hasSubmitted[msg.sender] = true;
        C.participantCount++;

        emit BidSubmitted(contestId, msg.sender, FHE.toBytes32(eBid));
    }

    // ---------------- Evaluation ----------------

    /**
     * @notice Owner finalizes the contest and records the best encrypted bid.
     *         The winner’s identity is not revealed — only handle of the lowest bid is stored.
     *         Decryption and comparison results happen off-chain via Relayer SDK.
     */
    function closeContest(uint256 contestId) external onlyOwner {
        Contest storage C = contests[contestId];
        require(C.exists, "Contest not found");
        require(!C.closed, "Already closed");
        require(C.participantCount >= C.minParticipants, "Not enough participants");

        // Initialize with a large encrypted number (max 65535)
        euint16 eBest = FHE.asEuint16(65535);

        // Compare all bids homomorphically
        for (uint256 i = 0; i < C.participants.length; i++) {
            euint16 eCurrent = C.bids[C.participants[i]];
            ebool isBetter = FHE.lt(eCurrent, eBest);
            eBest = FHE.select(isBetter, eCurrent, eBest);
        }

        C.eBestBid = eBest;
        C.closed = true;
        C.bestBidChosen = true;

        FHE.allowThis(eBest);
        FHE.allow(eBest, owner);

        emit ContestClosed(contestId, FHE.toBytes32(eBest));
    }

    // ---------------- Views ----------------

    function getMyBidHandle(uint256 contestId) external view returns (bytes32 bidHandle) {
        Contest storage C = contests[contestId];
        require(C.exists, "Contest not found");
        require(C.hasSubmitted[msg.sender], "No bid");
        return FHE.toBytes32(C.bids[msg.sender]);
    }

    function getBestBidHandle(uint256 contestId)
        external
        view
        returns (bytes32 bestBidHandle, bool closed)
    {
        Contest storage C = contests[contestId];
        require(C.exists, "Contest not found");
        return (FHE.toBytes32(C.eBestBid), C.closed);
    }
}
