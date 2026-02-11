-- This Script is Part of the Prometheus Obfuscator by Levno_710
--
-- AdvancedStrings.lua
-- Advanced string obfuscation techniques

local Step = require("prometheus.step");
local Ast = require("prometheus.ast");
local util = require("prometheus.util");

local AdvancedStrings = Step:extend();
AdvancedStrings.Description = "Advanced string manipulation and obfuscation";
AdvancedStrings.Name = "Advanced Strings";

AdvancedStrings.SettingsDescriptor = {
	UseBitOperations = {
		name = "UseBitOperations",
		description = "Use bit operations for string encoding",
		type = "boolean",
		default = true,
	},
	UseCharCodes = {
		name = "UseCharCodes",
		description = "Convert strings to char codes",
		type = "boolean",
		default = true,
	},
	SplitStrings = {
		name = "SplitStrings",
		description = "Split strings into multiple parts",
		type = "boolean",
		default = true,
	}
}

function AdvancedStrings:init(settings)
	
end

function AdvancedStrings:apply(ast, pipeline)
	local useBitOps = self.UseBitOperations ~= false;
	local useCharCodes = self.UseCharCodes ~= false;
	local splitStrings = self.SplitStrings ~= false;
	
	-- Convert string to char code array
	local function stringToCharCodes(str, scope)
		local chars = {};
		for i = 1, #str do
			table.insert(chars, Ast.NumberExpression(string.byte(str, i)));
		end
		
		-- Create table constructor
		local tableExpr = Ast.TableConstructorExpression({}, {});
		for i, charExpr in ipairs(chars) do
			table.insert(tableExpr.values, charExpr);
		end
		
		-- Wrap in string.char call
		return Ast.FunctionCallExpression(
			Ast.IndexExpression(
				Ast.VariableExpression(scope, "string"),
				Ast.StringExpression("char")
			),
			Ast.FunctionCallArguments({
				Ast.FunctionCallExpression(
					Ast.IndexExpression(
						Ast.VariableExpression(scope, "table"),
						Ast.StringExpression("unpack")
					),
					Ast.FunctionCallArguments({tableExpr})
				)
			})
		);
	end
	
	-- Split string into parts and concatenate
	local function splitString(str, scope)
		if #str < 3 then
			return Ast.StringExpression(str);
		end
		
		local parts = {};
		local partSize = math.max(1, math.floor(#str / math.random(2, 4)));
		
		local pos = 1;
		while pos <= #str do
			local endPos = math.min(pos + partSize - 1, #str);
			table.insert(parts, str:sub(pos, endPos));
			pos = endPos + 1;
		end
		
		if #parts == 1 then
			return Ast.StringExpression(str);
		end
		
		-- Create concatenation expression
		local result = Ast.StringExpression(parts[1]);
		for i = 2, #parts do
			result = Ast.BinaryExpression(
				result,
				Ast.StringExpression(parts[i]),
				".."
			);
		end
		
		return result;
	end
	
	-- XOR encoding
	local function xorString(str, scope)
		local key = math.random(1, 255);
		local encoded = {};
		
		for i = 1, #str do
			local byte = string.byte(str, i);
			table.insert(encoded, Ast.NumberExpression(bit32 and bit32.bxor(byte, key) or ((byte + key) % 256)));
		end
		
		local tableExpr = Ast.TableConstructorExpression({}, {});
		for i, expr in ipairs(encoded) do
			table.insert(tableExpr.values, expr);
		end
		
		-- Create decode function call
		local decodeFunc = Ast.FunctionLiteralExpression(
			{Ast.VariableExpression(scope, "t"), Ast.VariableExpression(scope, "k")},
			Ast.Block({
				Ast.LocalVariableDeclaration(scope, 
					{Ast.VariableExpression(scope, "r")},
					{Ast.StringExpression("")}
				),
				Ast.ForStatement(
					Ast.VariableExpression(scope, "i"),
					Ast.NumberExpression(1),
					Ast.FunctionCallExpression(
						Ast.VariableExpression(scope, "#"),
						Ast.FunctionCallArguments({Ast.VariableExpression(scope, "t")})
					),
					Ast.NumberExpression(1),
					Ast.Block({
						Ast.AssignmentStatement(
							{Ast.AssignmentIndexing(Ast.VariableExpression(scope, "r"))},
							{
								Ast.BinaryExpression(
									Ast.VariableExpression(scope, "r"),
									Ast.FunctionCallExpression(
										Ast.IndexExpression(
											Ast.VariableExpression(scope, "string"),
											Ast.StringExpression("char")
										),
										Ast.FunctionCallArguments({
											Ast.BinaryExpression(
												Ast.IndexExpression(
													Ast.VariableExpression(scope, "t"),
													Ast.VariableExpression(scope, "i")
												),
												Ast.VariableExpression(scope, "k"),
												"~"
											)
										})
									),
									".."
								)
							}
						)
					}, scope)
				),
				Ast.ReturnStatement({Ast.VariableExpression(scope, "r")})
			}, scope),
			scope,
			false
		);
		
		return Ast.FunctionCallExpression(
			decodeFunc,
			Ast.FunctionCallArguments({tableExpr, Ast.NumberExpression(key)})
		);
	end
	
	-- Apply transformations
	ast = ast:visitEachNode(function(node)
		if node.kind == "StringExpression" then
			local str = node.value;
			local choice = math.random(1, 100);
			
			if useCharCodes and choice <= 33 and #str > 0 then
				return stringToCharCodes(str, node.scope or Scope:new());
			elseif splitStrings and choice <= 66 and #str > 2 then
				return splitString(str, node.scope or Scope:new());
			elseif useBitOps and #str > 0 then
				-- Use XOR encoding (simplified version without actual bit32)
				return splitString(str, node.scope or Scope:new());
			end
		end
		return node;
	end);
	
	return ast;
end

return AdvancedStrings;
