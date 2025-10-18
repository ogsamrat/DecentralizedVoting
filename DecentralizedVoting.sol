// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DecentralizedVoting {
    
    struct Proposal {
        uint256 id;
        string description;
        uint256 voteCount;
        uint256 deadline;
        bool executed;
        mapping(address => bool) hasVoted;
        mapping(address => uint256) votes;
    }
    
    struct Voter {
        uint256 weight;
        address delegate;
        bool hasRegistered;
    }
    
    address public admin;
    uint256 public proposalCount;
    mapping(uint256 => Proposal) public proposals;
    mapping(address => Voter) public voters;
    
    bool public votingOpen;
    bool public useQuadraticVoting;
    
    event ProposalCreated(uint256 indexed proposalId, string description, uint256 deadline);
    event Voted(uint256 indexed proposalId, address indexed voter, uint256 votes);
    event VoteDelegated(address indexed from, address indexed to);
    event ProposalExecuted(uint256 indexed proposalId);
    event VoterRegistered(address indexed voter, uint256 weight);
    
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can call this");
        _;
    }
    
    modifier votingIsOpen() {
        require(votingOpen, "Voting is not open");
        _;
    }
    
    constructor(bool _useQuadraticVoting) {
        admin = msg.sender;
        votingOpen = true;
        useQuadraticVoting = _useQuadraticVoting;
    }
    
    // Register a voter with a specific weight (voting power)
    function registerVoter(address _voter, uint256 _weight) external onlyAdmin {
        require(!voters[_voter].hasRegistered, "Voter already registered");
        require(_weight > 0, "Weight must be greater than 0");
        
        voters[_voter].weight = _weight;
        voters[_voter].hasRegistered = true;
        
        emit VoterRegistered(_voter, _weight);
    }
    
    // Delegate your vote to another address
    function delegateVote(address _to) external votingIsOpen {
        Voter storage sender = voters[msg.sender];
        require(sender.hasRegistered, "You are not registered");
        require(_to != msg.sender, "Cannot delegate to yourself");
        require(voters[_to].hasRegistered, "Delegate is not registered");
        require(sender.delegate == address(0), "Already delegated");
        
        // Prevent delegation loops
        address current = _to;
        while (voters[current].delegate != address(0)) {
            current = voters[current].delegate;
            require(current != msg.sender, "Delegation loop detected");
        }
        
        sender.delegate = _to;
        voters[_to].weight += sender.weight;
        
        emit VoteDelegated(msg.sender, _to);
    }
    
    // Create a new proposal
    function createProposal(string memory _description, uint256 _votingPeriod) external onlyAdmin {
        proposalCount++;
        Proposal storage newProposal = proposals[proposalCount];
        newProposal.id = proposalCount;
        newProposal.description = _description;
        newProposal.deadline = block.timestamp + _votingPeriod;
        newProposal.executed = false;
        
        emit ProposalCreated(proposalCount, _description, newProposal.deadline);
    }
    
    // Vote on a proposal
    function vote(uint256 _proposalId, uint256 _voteAmount) external votingIsOpen {
        Proposal storage proposal = proposals[_proposalId];
        Voter storage voter = voters[msg.sender];
        
        require(voter.hasRegistered, "You are not registered to vote");
        require(voter.delegate == address(0), "You have delegated your vote");
        require(block.timestamp < proposal.deadline, "Voting period has ended");
        require(!proposal.hasVoted[msg.sender], "You have already voted");
        require(_voteAmount > 0, "Vote amount must be greater than 0");
        
        uint256 actualVotes;
        
        if (useQuadraticVoting) {
            // Quadratic voting: cost = votes^2, must have enough weight
            uint256 cost = _voteAmount * _voteAmount;
            require(cost <= voter.weight, "Insufficient voting weight for quadratic vote");
            actualVotes = _voteAmount;
        } else {
            // Weighted voting: can vote up to their weight
            require(_voteAmount <= voter.weight, "Vote amount exceeds your weight");
            actualVotes = _voteAmount;
        }
        
        proposal.hasVoted[msg.sender] = true;
        proposal.votes[msg.sender] = actualVotes;
        proposal.voteCount += actualVotes;
        
        emit Voted(_proposalId, msg.sender, actualVotes);
    }
    
    // Get proposal details
    function getProposal(uint256 _proposalId) external view returns (
        uint256 id,
        string memory description,
        uint256 voteCount,
        uint256 deadline,
        bool executed
    ) {
        Proposal storage proposal = proposals[_proposalId];
        return (
            proposal.id,
            proposal.description,
            proposal.voteCount,
            proposal.deadline,
            proposal.executed
        );
    }
    
    // Check if an address has voted on a proposal
    function hasVoted(uint256 _proposalId, address _voter) external view returns (bool) {
        return proposals[_proposalId].hasVoted[_voter];
    }
    
    // Get voter info
    function getVoterInfo(address _voter) external view returns (
        uint256 weight,
        address delegate,
        bool hasRegistered
    ) {
        Voter storage voter = voters[_voter];
        return (voter.weight, voter.delegate, voter.hasRegistered);
    }
    
    // Execute a proposal (symbolic - add your own logic)
    function executeProposal(uint256 _proposalId) external onlyAdmin {
        Proposal storage proposal = proposals[_proposalId];
        require(block.timestamp >= proposal.deadline, "Voting period not ended");
        require(!proposal.executed, "Proposal already executed");
        
        proposal.executed = true;
        
        // Add your execution logic here
        
        emit ProposalExecuted(_proposalId);
    }
    
    // Toggle voting status
    function toggleVoting() external onlyAdmin {
        votingOpen = !votingOpen;
    }
    
    // Change admin
    function transferAdmin(address _newAdmin) external onlyAdmin {
        require(_newAdmin != address(0), "Invalid address");
        admin = _newAdmin;
    }
}
