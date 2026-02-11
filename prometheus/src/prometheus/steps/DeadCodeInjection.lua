-- This Script is Part of the Prometheus Obfuscator by Levno_710
--
-- DeadCodeInjection.lua
-- Injects code that never executes to confuse analysis

local Step = require("prometheus.step");
local Ast = require("prometheus.ast");

local DeadCodeInjection = Step:extend();
DeadCodeInjection.Description = "Injects dead code that never executes";
DeadCodeInjection.Name = "Dead Code Injection";

DeadCodeInjection.SettingsDescriptor = {
	Amount = {
		name = "Amount",
		description = "Amount of dead code to inject (0-100)",
		type = "number",
		default = 40,
	}
}

function DeadCodeInjection:init(settings)
	
end

function DeadCodeInjection:apply(ast, pipeline)
	local amount = self.Amount or 40;
	
	-- Generate random dead code snippets
	local function generateDeadCode(scope)
		local deadCodeTypes = {
			-- Unreachable after return
			function()
				return {
					Ast.LocalVariableDeclaration(scope, {}, {
						Ast.NumberExpression(math.random(1, 1000))
					}),
				};
			end,
			-- Function that never gets called
			function()
				local funcScope = Scope:new(scope);
				local body = Ast.Block({
					Ast.LocalVariableDeclaration(funcScope, {}, {
						Ast.StringExpression(util.generateRandomString(10))
					}),
				}, funcScope);
				
				return {
					Ast.LocalVariableDeclaration(scope, {}, {
						Ast.FunctionLiteralExpression({}, body, funcScope, false)
					}),
				};
			end,
			-- Impossible condition
			function()
				local condition = Ast.BinaryExpression(
					Ast.NumberExpression(1),
					Ast.NumberExpression(2),
					">"
				);
				
				local body = Ast.Block({
					Ast.LocalVariableDeclaration(scope, {}, {
						Ast.StringExpression("dead")
					}),
				}, scope);
				
				return {
					Ast.IfStatement(condition, body, {}, nil)
				};
			end,
			-- While false loop
			function()
				local body = Ast.Block({
					Ast.LocalVariableDeclaration(scope, {}, {
						Ast.NumberExpression(42)
					}),
					Ast.BreakStatement(),
				}, scope);
				
				return {
					Ast.WhileStatement(Ast.BooleanExpression(false), body)
				};
			end,
			-- Complex mathematical dead code
			function()
				local operations = {
					function()
						-- (x * 0) + (y * 0) + (z * 0)
						return Ast.BinaryExpression(
							Ast.BinaryExpression(
								Ast.BinaryExpression(
									Ast.NumberExpression(math.random(1, 100)),
									Ast.NumberExpression(0),
									"*"
								),
								Ast.BinaryExpression(
									Ast.NumberExpression(math.random(1, 100)),
									Ast.NumberExpression(0),
									"*"
								),
								"+"
							),
							Ast.BinaryExpression(
								Ast.NumberExpression(math.random(1, 100)),
								Ast.NumberExpression(0),
								"*"
							),
							"+"
						);
					end,
				};
				
				return {
					Ast.LocalVariableDeclaration(scope, {}, {
						operations[math.random(1, #operations)]()
					}),
				};
			end,
		};
		
		return deadCodeTypes[math.random(1, #deadCodeTypes)]();
	end
	
	-- Inject dead code into blocks
	ast = ast:visitEachNode(function(node)
		if node.kind == "Block" and math.random(100) <= amount and #node.body > 0 then
			local newBody = {};
			
			for i, stat in ipairs(node.body) do
				table.insert(newBody, stat);
				
				-- Inject dead code after some statements
				if math.random(100) <= amount and stat.kind ~= "ReturnStatement" then
					local deadCode = generateDeadCode(node.scope);
					for _, dc in ipairs(deadCode) do
						table.insert(newBody, dc);
					end
				end
			end
			
			-- Also inject at the beginning sometimes
			if math.random(100) <= amount / 2 then
				local deadCode = generateDeadCode(node.scope);
				for i = #deadCode, 1, -1 do
					table.insert(newBody, 1, deadCode[i]);
				end
			end
			
			node.body = newBody;
		end
		return node;
	end);
	
	return ast;
end

return DeadCodeInjection;
