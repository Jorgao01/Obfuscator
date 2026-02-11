-- This Script is Part of the Prometheus Obfuscator by Levno_710
--
-- ControlFlowFlattening.lua
-- This Step will flatten the control flow making it harder to analyze

local Step = require("prometheus.step");
local Ast = require("prometheus.ast");
local Scope = require("prometheus.scope");
local util = require("prometheus.util");

local ControlFlowFlattening = Step:extend();
ControlFlowFlattening.Description = "Flattens the control flow using switch-case pattern";
ControlFlowFlattening.Name = "Control Flow Flattening";

ControlFlowFlattening.SettingsDescriptor = {
	Intensity = {
		name = "Intensity",
		description = "How many blocks to flatten (0-100)",
		type = "number",
		default = 50,
	}
}

function ControlFlowFlattening:init(settings)
	
end

function ControlFlowFlattening:apply(ast, pipeline)
	local intensity = self.Intensity or 50;
	
	-- Helper to create state variable
	local function createStateVar(scope)
		local id = scope:addVariable();
		return Ast.VariableExpression(scope, id);
	end
	
	-- Helper to create case blocks
	local function flattenBlock(block, scope)
		if #block.body < 2 or math.random(100) > intensity then
			return block;
		end
		
		local stateVar = createStateVar(scope);
		local cases = {};
		local stateNum = 1;
		
		-- Convert each statement to a case
		for i, stat in ipairs(block.body) do
			local nextState = (i < #block.body) and (stateNum + 1) or 0;
			
			table.insert(cases, {
				state = stateNum,
				body = {stat},
				next = nextState,
			});
			
			stateNum = stateNum + 1;
		end
		
		-- Create the flattened while loop
		local whileBody = {};
		
		for _, case in ipairs(cases) do
			local condition = Ast.BinaryExpression(
				stateVar,
				Ast.NumberExpression(case.state),
				"=="
			);
			
			local thenBody = util.shallowCopy(case.body);
			if case.next > 0 then
				table.insert(thenBody, Ast.AssignmentStatement({
					Ast.AssignmentIndexing(stateVar)
				}, {
					Ast.NumberExpression(case.next)
				}));
			else
				table.insert(thenBody, Ast.BreakStatement());
			end
			
			local ifStat = Ast.IfStatement(condition, Ast.Block(thenBody, scope), {}, nil);
			table.insert(whileBody, ifStat);
		end
		
		-- Initialize state
		local initState = Ast.LocalVariableDeclaration(scope, {
			Ast.VariableExpression(scope, stateVar.id)
		}, {
			Ast.NumberExpression(1)
		});
		
		local whileLoop = Ast.WhileStatement(
			Ast.BooleanExpression(true),
			Ast.Block(whileBody, scope)
		);
		
		return Ast.Block({initState, whileLoop}, scope);
	end
	
	-- Apply to all blocks
	ast = ast:visitEachNode(function(node)
		if node.kind == "Block" and node.scope then
			return flattenBlock(node, node.scope);
		end
	end);
	
	return ast;
end

return ControlFlowFlattening;
