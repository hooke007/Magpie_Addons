// 移植自 https://github.com/hooke007/mpv_PlayKit/blob/main/portable_config/shaders/SSim/kSSIM_dscale_rgb.glsl

//!MAGPIE EFFECT
//!VERSION 4

#include "StubDefs.hlsli"

//!TEXTURE
Texture2D INPUT;

//!TEXTURE
Texture2D OUTPUT;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT INPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D SSIM_L_X;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT INPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D SSIM_H_X;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D SSIM_L;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D SSIM_H;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D SSIM_M;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D SSIM_R;

//!COMMON

int ReflectIndex(int index, int size) {
	const int period = 2 * size;
	index %= period;
	if (index < 0) {
		index += period;
	}

	return index < size ? index : period - 1 - index;
}

float CubicWeight(float distance) {
	distance = abs(distance);
	const float d2 = distance * distance;
	const float d3 = d2 * distance;

	if (distance <= 1.0) {
		return 1.5 * d3 - 2.5 * d2 + 1.0;
	}
	if (distance < 2.0) {
		return -0.5 * d3 + 2.5 * d2 - 4.0 * distance + 2.0;
	}
	return 0.0;
}

//!PASS 1
//!DESC horizontal L
//!STYLE PS
//!IN INPUT
//!OUT SSIM_L_X

float4 Pass1(float2 pos) {
	const uint2 sourceSize = GetInputSize();
	const float center = pos.x * (float)sourceSize.x - 0.5;
	const float scale = (float)sourceSize.x / (float)GetOutputSize().x;
	const float filterScale = max(scale, 1.0);
	const int first = (int)floor(center - 2.0 * filterScale);
	const int last = (int)ceil(center + 2.0 * filterScale);
	const int sourceY = clamp(
		(int)floor(pos.y * (float)sourceSize.y),
		0,
		(int)sourceSize.y - 1
	);

	float4 valueSum = 0.0;
	float weightSum = 0.0;
	[loop]
	for (int sourceX = first; sourceX <= last; ++sourceX) {
		const float distance = ((float)sourceX - center) / filterScale;
		if (abs(distance) >= 2.0) {
			continue;
		}

		const float weight = CubicWeight(distance) / filterScale;
		const int reflectedX = ReflectIndex(sourceX, (int)sourceSize.x);
		valueSum += weight *
			INPUT.Load(int3(reflectedX, sourceY, 0));
		weightSum += weight;
	}

	return valueSum / weightSum;
}


//!PASS 2
//!DESC horizontal H
//!STYLE PS
//!IN INPUT
//!OUT SSIM_H_X

float4 Pass2(float2 pos) {
	const uint2 sourceSize = GetInputSize();
	const float center = pos.x * (float)sourceSize.x - 0.5;
	const float scale = (float)sourceSize.x / (float)GetOutputSize().x;
	const float filterScale = max(scale, 1.0);
	const int first = (int)floor(center - 2.0 * filterScale);
	const int last = (int)ceil(center + 2.0 * filterScale);
	const int sourceY = clamp(
		(int)floor(pos.y * (float)sourceSize.y),
		0,
		(int)sourceSize.y - 1
	);

	float3 valueSum = 0.0;
	float weightSum = 0.0;
	[loop]
	for (int sourceX = first; sourceX <= last; ++sourceX) {
		const float distance = ((float)sourceX - center) / filterScale;
		if (abs(distance) >= 2.0) {
			continue;
		}

		const float weight = CubicWeight(distance) / filterScale;
		const int reflectedX = ReflectIndex(sourceX, (int)sourceSize.x);
		const float3 value =
			INPUT.Load(int3(reflectedX, sourceY, 0)).rgb;
		valueSum += weight * value * value;
		weightSum += weight;
	}

	return float4(valueSum / weightSum, 0.0);
}


//!PASS 3
//!DESC vertical L
//!STYLE PS
//!IN SSIM_L_X
//!OUT SSIM_L

float4 Pass3(float2 pos) {
	const uint2 sourceSize = uint2(GetOutputSize().x, GetInputSize().y);
	const float center = pos.y * (float)sourceSize.y - 0.5;
	const float scale = (float)sourceSize.y / (float)GetOutputSize().y;
	const float filterScale = max(scale, 1.0);
	const int first = (int)floor(center - 2.0 * filterScale);
	const int last = (int)ceil(center + 2.0 * filterScale);
	const int sourceX = clamp(
		(int)floor(pos.x * (float)sourceSize.x),
		0,
		(int)sourceSize.x - 1
	);

	float4 valueSum = 0.0;
	float weightSum = 0.0;
	[loop]
	for (int sourceY = first; sourceY <= last; ++sourceY) {
		const float distance = ((float)sourceY - center) / filterScale;
		if (abs(distance) >= 2.0) {
			continue;
		}

		const float weight = CubicWeight(distance) / filterScale;
		const int reflectedY = ReflectIndex(sourceY, (int)sourceSize.y);
		valueSum += weight *
			SSIM_L_X.Load(int3(sourceX, reflectedY, 0));
		weightSum += weight;
	}

	return valueSum / weightSum;
}


//!PASS 4
//!DESC vertical H
//!STYLE PS
//!IN SSIM_H_X
//!OUT SSIM_H

float4 Pass4(float2 pos) {
	const uint2 sourceSize = uint2(GetOutputSize().x, GetInputSize().y);
	const float center = pos.y * (float)sourceSize.y - 0.5;
	const float scale = (float)sourceSize.y / (float)GetOutputSize().y;
	const float filterScale = max(scale, 1.0);
	const int first = (int)floor(center - 2.0 * filterScale);
	const int last = (int)ceil(center + 2.0 * filterScale);
	const int sourceX = clamp(
		(int)floor(pos.x * (float)sourceSize.x),
		0,
		(int)sourceSize.x - 1
	);

	float3 valueSum = 0.0;
	float weightSum = 0.0;
	[loop]
	for (int sourceY = first; sourceY <= last; ++sourceY) {
		const float distance = ((float)sourceY - center) / filterScale;
		if (abs(distance) >= 2.0) {
			continue;
		}

		const float weight = CubicWeight(distance) / filterScale;
		const int reflectedY = ReflectIndex(sourceY, (int)sourceSize.y);
		valueSum += weight *
			SSIM_H_X.Load(int3(sourceX, reflectedY, 0)).rgb;
		weightSum += weight;
	}

	return float4(valueSum / weightSum, 0.0);
}


//!PASS 5
//!DESC local mean
//!STYLE PS
//!IN SSIM_L
//!OUT SSIM_M

float4 Pass5(float2 pos) {
	const uint2 size = GetOutputSize();
	const int2 base = (int2)floor(pos * (float2)size);

	float3 mean = 0.0;
	[unroll]
	for (int y = -1; y <= 1; ++y) {
		[unroll]
		for (int x = -1; x <= 1; ++x) {
			const int2 pixel = clamp(
				base + int2(x, y),
				int2(0, 0),
				(int2)size - 1
			);
			mean += SSIM_L.Load(int3(pixel, 0)).rgb;
		}
	}
	mean /= 9.0;

	return float4(mean, 1.0);
}


//!PASS 6
//!DESC local gain
//!STYLE PS
//!IN SSIM_L, SSIM_H, SSIM_M
//!OUT SSIM_R

float4 Pass6(float2 pos) {
	const uint2 size = GetOutputSize();
	const int2 base = (int2)floor(pos * (float2)size);

	float3 lowSquareSum = 0.0;
	float3 highSum = 0.0;
	[unroll]
	for (int y = -1; y <= 1; ++y) {
		[unroll]
		for (int x = -1; x <= 1; ++x) {
			const int2 pixel = clamp(
				base + int2(x, y),
				int2(0, 0),
				(int2)size - 1
			);
			const float3 low = SSIM_L.Load(int3(pixel, 0)).rgb;
			lowSquareSum += low * low;
			highSum += SSIM_H.Load(int3(pixel, 0)).rgb;
		}
	}

	lowSquareSum /= 9.0;
	highSum /= 9.0;

	const float3 mean = SSIM_M.Load(int3(base, 0)).rgb;
	const float3 meanSquare = mean * mean;
	const float3 lowVariance = lowSquareSum - meanSquare;
	const float3 highVariance = highSum - meanSquare;
	float3 gain = 0.0;

	if (lowVariance.x >= 1.0e-6) {
		gain.x = sqrt(max(highVariance.x, 0.0) / lowVariance.x);
	}
	if (lowVariance.y >= 1.0e-6) {
		gain.y = sqrt(max(highVariance.y, 0.0) / lowVariance.y);
	}
	if (lowVariance.z >= 1.0e-6) {
		gain.z = sqrt(max(highVariance.z, 0.0) / lowVariance.z);
	}

	return float4(gain, 1.0);
}


//!PASS 7
//!DESC final correction
//!STYLE PS
//!IN SSIM_L, SSIM_M, SSIM_R
//!OUT OUTPUT

float4 Pass7(float2 pos) {
	const uint2 size = GetOutputSize();
	const int2 base = (int2)floor(pos * (float2)size);

	float3 meanSum = 0.0;
	float3 gainSum = 0.0;
	float3 productSum = 0.0;
	[unroll]
	for (int y = -1; y <= 1; ++y) {
		[unroll]
		for (int x = -1; x <= 1; ++x) {
			const int2 pixel = clamp(
				base + int2(x, y),
				int2(0, 0),
				(int2)size - 1
			);
			const float3 mean = SSIM_M.Load(int3(pixel, 0)).rgb;
			const float3 gain = SSIM_R.Load(int3(pixel, 0)).rgb;
			meanSum += mean;
			gainSum += gain;
			productSum += mean * gain;
		}
	}

	meanSum /= 9.0;
	gainSum /= 9.0;
	productSum /= 9.0;

	const float4 low = SSIM_L.Load(int3(base, 0));
	return float4(meanSum + gainSum * low.rgb - productSum, low.a);
}

