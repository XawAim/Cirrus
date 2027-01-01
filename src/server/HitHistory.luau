--!strict
-- Серверные снимки. Персонажи остаются на месте даже во время проверки прошлого.
local History = {}
type Pose = { frame: CFrame, half: Vector3 }
type Sample = { time: number, center: Vector3, radius: number, boxes: { [BasePart]: Pose } }
export type Tracks = { [Model]: { Sample } }

function History.delay(ping: number, limit: number): number
	return if ping > 0 and ping < math.huge then math.min(ping * 0.5, limit) else 0
end

function History.capture(
	tracks: Tracks,
	model: Model,
	center: Vector3,
	now: number,
	window: number,
	teleport: number,
	zone: (string) -> string,
	damage: { [string]: number }
)
	local samples = tracks[model] or {}
	local last = samples[#samples]
	if last and ((last.center - center).Magnitude > teleport or now <= last.time or now - last.time > window) then
		table.clear(samples)
	end
	-- Сохраняем соседний снимок для интерполяции на границе окна.
	while #samples >= 2 and samples[2].time <= now - window do
		table.remove(samples, 1)
	end
	local boxes: { [BasePart]: Pose } = {}
	local radius = 0
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.CanQuery and damage[zone(part.Name)] then
			local half = part.Size * 0.5
			local frame = part.CFrame
			boxes[part] = { frame = frame, half = half }
			radius = math.max(radius, (frame.Position - center).Magnitude + half.Magnitude)
		end
	end
	table.insert(samples, { time = now, center = center, radius = radius, boxes = boxes })
	tracks[model] = samples
end

local function slab(p: number, d: number, half: number, lo: number, hi: number): (number, number)
	if math.abs(d) < 1e-8 then
		if math.abs(p) > half then
			return 1, 0
		end
		return lo, hi
	end
	local a, b = (-half - p) / d, (half - p) / d
	return math.max(lo, math.min(a, b)), math.min(hi, math.max(a, b))
end

local function intersect(frame: CFrame, half: Vector3, origin: Vector3, direction: Vector3, limit: number): number?
	local p = frame:PointToObjectSpace(origin)
	local d = frame:VectorToObjectSpace(direction)
	local lo, hi = slab(p.X, d.X, half.X, 0, limit)
	lo, hi = slab(p.Y, d.Y, half.Y, lo, hi)
	lo, hi = slab(p.Z, d.Z, half.Z, lo, hi)
	return if lo <= hi then lo else nil
end

function History.closest(
	tracks: Tracks,
	ignore: { [Model]: boolean },
	at: number,
	origin: Vector3,
	direction: Vector3,
	limit: number
): (BasePart?, number)
	local best: BasePart? = nil
	for model, samples in tracks do
		if ignore[model] or at < samples[1].time - 1e-7 then
			continue
		end
		local i = #samples
		while i > 1 and samples[i].time > at do
			i -= 1
		end
		local a = samples[i]
		local b = samples[i + 1] or a
		local alpha = if a == b then 0 else math.clamp((at - a.time) / (b.time - a.time), 0, 1)
		local offset = a.center:Lerp(b.center, alpha) - origin
		local along = math.clamp(offset:Dot(direction), 0, limit)
		if (offset - direction * along).Magnitude > math.max(a.radius, b.radius) then
			continue
		end
		for part, pose in a.boxes do
			local nextPose = b.boxes[part]
			if not nextPose or part.Parent ~= model then
				continue
			end
			local frame = pose.frame:Lerp(nextPose.frame, alpha)
			local distance = intersect(frame, pose.half, origin, direction, limit)
			if distance and distance < limit then
				best, limit = part, distance
			end
		end
	end
	return best, limit
end

return table.freeze(History)
