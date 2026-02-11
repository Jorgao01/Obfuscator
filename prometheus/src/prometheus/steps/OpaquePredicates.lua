-- This Script is Part of the Prometheus Obfuscator by Levno_710
--
-- OpaquePredicates.lua
-- Adds conditions that always evaluate to true/false but look dynamic

local Step = require("prometheus.step");
local Ast = require("prometheus.ast");
local util = require("prometheus.util");

local OpaquePredicates = Step:extend();
OpaquePredicates.Description = "Adds opaque predicates to confuse static analysis";
OpaquePredicates.Name = "Opaque Predicates";

OpaquePredicates.SettingsDescriptor = {
	Frequency = {
		name = "Frequency",
		description = "How often to inject predicates (0-100)",
		type = "number",
		default = 30,
	}
}

function OpaquePredicates:init(settings)
	
end

function OpaquePredicates:apply(ast, pipeline)
	local frequency = self.Frequency or 30;
	
	-- Collection of always-true predicates
	local function getAlwaysTruePredicate()
		local predicates = {
			-- (x * 2) % 2 == 0
			function()
				local x = Ast.NumberExpression(math.random(1, 100));
				return Ast.BinaryExpression(
					Ast.BinaryExpression(
						Ast.BinaryExpression(x, Ast.NumberExpression(2), "*"),
						Ast.NumberExpression(2),
						"%"
					),
					Ast.NumberExpression(0),
					"=="
				);
			end,
			-- (x^2 >= 0) for any x
			function()
				local x = Ast.NumberExpression(math.random(-100, 100));
				return Ast.BinaryExpression(
					Ast.BinaryExpression(x, Ast.NumberExpression(2), "^"),
					Ast.NumberExpression(0),
					">="
				);
			end,
			-- (x * 0 == 0)
			function()
				local x = Ast.NumberExpression(math.random(1, 1000));
				return Ast.BinaryExpression(
					Ast.BinaryExpression(x, Ast.NumberExpression(0), "*"),
					Ast.NumberExpression(0),
					"=="
				);
			end,
			-- (x + 1 > x)
			function()
				local x = Ast.NumberExpression(math.random(1, 100));
				return Ast.BinaryExpression(
					Ast.BinaryExpression(x, Ast.NumberExpression(1), "+"),
					x,
					">"
				);
			end,
		};
		
		return predicates[math.random(1, #predicates)]();
	end
	
	-- Collection of always-false predicates
	local function getAlwaysFalsePredicate()
		local predicates = {
			-- (x * 0 == 1)
			function()
				local x = Ast.NumberExpression(math.random(1, 100));
				return Ast.BinaryExpression(
					Ast.BinaryExpression(x, Ast.NumberExpression(0), "*"),
					Ast.NumberExpression(1),
					"=="
				);
			end,
			-- (x < x)
			function()
				local x = Ast.NumberExpression(math.random(1, 100));
				return Ast.BinaryExpression(x, x, "<");
			end,
			-- (x^2 < 0)
			function()
				local x = Ast.NumberExpression(math.random(1, 100));
				return Ast.BinaryExpression(
					Ast.BinaryExpression(x, Ast.NumberExpression(2), "^"),
					Ast.NumberExpression(0),
					"<"
				);
			end,
		};
		
		return predicates[math.random(1, #predicates)]();
	end
	
	-- Wrap statements in opaque if-statements
	ast = ast:visitEachNode(function(node)
		if node.kind == "Block" and math.random(100) <= frequency then
			local newBody = {};
			
			for i, stat in ipairs(node.body) do
				if math.random(100) <= frequency and stat.kind ~= "ReturnStatement" then
					-- Wrap in always-true condition
					local condition = getAlwaysTruePredicate();
					local thenBlock = Ast.Block({stat}, node.scope);
					
					-- Sometimes add an always-false else with junk
					local elseBlock = nil;
					if math.random(100) <= 50 then
						local junkStat = Ast.LocalVariableDeclaration(
							node.scope,
							{},
							{Ast.NumberExpression(0)}
						);
						elseBlock = Ast.Block({junkStat}, node.scope);
					end
					
					local ifStat = Ast.IfStatement(condition, thenBlock, {}, elseBlock);
					table.insert(newBody, ifStat);
				else
					table.insert(newBody, stat);
				end
			end
			
			node.body = newBody;
		end
		return node;
	end);
	
	return ast;
end

return OpaquePredicates;
