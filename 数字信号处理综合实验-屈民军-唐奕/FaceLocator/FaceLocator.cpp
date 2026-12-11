// FaceLocator.cpp : Defines the initialization routines for the DLL.
#include "stdafx.h"
#include "FaceLocator.h"
#include "BufStruct.h"
#include "ImageProc.h"

#ifdef _DEBUG
#define new DEBUG_NEW
#undef THIS_FILE
static char THIS_FILE[] = __FILE__;
#endif
//	Note!
//
//		If this DLL is dynamically linked against the MFC
//		DLLs, any functions exported from this DLL which
//		call into MFC must have the AFX_MANAGE_STATE macro
//		added at the very beginning of the function.
//
//		For example:
//
//		extern "C" BOOL PASCAL EXPORT ExportedFunction()
//		{
//			AFX_MANAGE_STATE(AfxGetStaticModuleState());
//			// normal function body here
//		}
//
//		It is very important that this macro appear in each
//		function, prior to any calls into MFC.  This means that
//		it must appear as the first statement within the 
//		function, even before any object variable declarations
//		as their constructors may generate calls into the MFC
//		DLL.
//
//		Please see MFC Technical Notes 33 and 58 for additional
//		details.
//
/////////////////////////////////////////////////////////////////////////////
// CFaceLocatorApp
BEGIN_MESSAGE_MAP(CFaceLocatorApp, CWinApp)
	//{{AFX_MSG_MAP(CFaceLocatorApp)
		// NOTE - the ClassWizard will add and remove mapping macros here.
		//    DO NOT EDIT what you see in these blocks of generated code!
	//}}AFX_MSG_MAP
END_MESSAGE_MAP()
/////////////////////////////////////////////////////////////////////////////
// CFaceLocatorApp construction
CFaceLocatorApp::CFaceLocatorApp()
{
	// TODO: add construction code here,
	// Place all significant initialization in InitInstance
}
/////////////////////////////////////////////////////////////////////////////
// The one and only CFaceLocatorApp object
CFaceLocatorApp theApp;
char sInfo[] = "人脸跟踪-基于彩色信息的人脸分割处理插件";
bool bLastPlugin = false;
DLL_EXP void ON_PLUGIN_BELAST(bool bLast)
{
	AFX_MANAGE_STATE(AfxGetStaticModuleState());//模块状态切换
	bLastPlugin = bLast;
}
DLL_EXP LPCTSTR ON_PLUGININFO(void)
{
	AFX_MANAGE_STATE(AfxGetStaticModuleState());//模块状态切换
	return sInfo;
}
DLL_EXP void ON_INITPLUGIN(LPVOID lpParameter)
{
	AFX_MANAGE_STATE(AfxGetStaticModuleState());//模块状态切换
	//theApp.dlg.Create(IDD_PLUGIN_SETUP);
	//theApp.dlg.ShowWindow(SW_HIDE);
}
DLL_EXP int ON_PLUGINCTRL(int nMode,void* pParameter)
{
	AFX_MANAGE_STATE(AfxGetStaticModuleState());
	int nRet = 0;
	switch(nMode)
	{
	case 0:
		{
			//theApp.dlg.ShowWindow(SW_SHOWNORMAL);
			//theApp.dlg.SetWindowPos(NULL,0,0,0,0,SWP_NOMOVE|SWP_NOSIZE|SWP_FRAMECHANGED);
		}
		break;
	}
	return nRet;
}

/****************************************************************************************/
/*                       自定义形态学处理辅助函数（带参数 N 的可分离优化）                */
/****************************************************************************************/

// 1. 水平方向腐蚀 (N x 1)
DLL_EXP void HorizontalErode(BYTE* pSrc, BYTE* pDst, int w, int h, int N)
{
	int halfN = N / 2;
	for (int y = 0; y < h; y++)
	{
		for (int x = 0; x < w; x++)
		{
			bool isMin = true;
			for (int dx = -halfN; dx <= halfN; dx++)
			{
				int nx = x + dx;
				if (nx >= 0 && nx < w)
				{
					if (pSrc[y * w + nx] == 0)
					{
						isMin = false;
						break;
					}
				}
			}
			pDst[y * w + x] = isMin ? 255 : 0;
		}
	}
}

// 2. 垂直方向腐蚀 (1 x N)
void VerticalErode(BYTE* pSrc, BYTE* pDst, int w, int h, int N)
{
	int halfN = N / 2;
	for (int y = 0; y < h; y++)
	{
		for (int x = 0; x < w; x++)
		{
			bool isMin = true;
			for (int dy = -halfN; dy <= halfN; dy++)
			{
				int ny = y + dy;
				if (ny >= 0 && ny < h)
				{
					if (pSrc[ny * w + x] == 0)
					{
						isMin = false;
						break;
					}
				}
			}
			pDst[y * w + x] = isMin ? 255 : 0;
		}
	}
}

// 3. N×N 腐蚀运算（先水平后垂直）
void CustomErode(BYTE* pImg, BYTE* pTemp1, int w, int h, int N)
{
	HorizontalErode(pImg, pTemp1, w, h, N);
	VerticalErode(pTemp1, pImg, w, h, N);
}

// 4. 水平方向膨胀 (N x 1)
void HorizontalDilate(BYTE* pSrc, BYTE* pDst, int w, int h, int N)
{
	int halfN = N / 2;
	for (int y = 0; y < h; y++)
	{
		for (int x = 0; x < w; x++)
		{
			bool isMax = false;
			for (int dx = -halfN; dx <= halfN; dx++)
			{
				int nx = x + dx;
				if (nx >= 0 && nx < w)
				{
					if (pSrc[y * w + nx] == 255)
					{
						isMax = true;
						break;
					}
				}
			}
			pDst[y * w + x] = isMax ? 255 : 0;
		}
	}
}

// 5. 垂直方向膨胀 (1 x N)
void VerticalDilate(BYTE* pSrc, BYTE* pDst, int w, int h, int N)
{
	int halfN = N / 2;
	for (int y = 0; y < h; y++)
	{
		for (int x = 0; x < w; x++)
		{
			bool isMax = false;
			for (int dy = -halfN; dy <= halfN; dy++)
			{
				int ny = y + dy;
				if (ny >= 0 && ny < h)
				{
					if (pSrc[ny * w + x] == 255)
					{
						isMax = true;
						break;
					}
				}
			}
			pDst[y * w + x] = isMax ? 255 : 0;
		}
	}
}

// 6. N×N 膨胀运算（先水平后垂直）
void CustomDilate(BYTE* pImg, BYTE* pTemp1, int w, int h, int N)
{
	HorizontalDilate(pImg, pTemp1, w, h, N);
	VerticalDilate(pTemp1, pImg, w, h, N);
}

// 7. 开运算：先腐蚀后膨胀
void CustomOpen(BYTE* pImg, BYTE* pTemp1, BYTE* pTemp2, int w, int h, int N)
{
	CustomErode(pImg, pTemp1, w, h, N);
	CustomDilate(pImg, pTemp2, w, h, N);
}

// 8. 闭运算：先膨胀后腐蚀
void CustomClose(BYTE* pImg, BYTE* pTemp1, BYTE* pTemp2, int w, int h, int N)
{
	CustomDilate(pImg, pTemp1, w, h, N);
	CustomErode(pImg, pTemp2, w, h, N);
}


/******************************************************************/
/*         连通域标记、等价表整理、重编号与图片代换函数           */
/******************************************************************/
DLL_EXP void ConnectedComponentLabeling(BYTE* pImg, int w, int h, aRect& faceRect, bool& bFound)
{
	int* tempImage = new int[w * h];
	memset(tempImage, 0, w * h * sizeof(int));

	int LK[1024];
	for (int i = 0; i < 1024; i++) {
		LK[i] = i;
	}

	// 第一步：连通域临时标记
	int index = 1;
	int left = 0, up = 0, Lmin = 0, Lmax = 0;

	for (int i = 0; i < h * w; i += w)
	{
		for (int j = 0; j < w; j++)
		{
			if (pImg[i + j] == 0) continue;

			if (j == 0 && i == 0) {
				tempImage[i + j] = index++;
			}
			else if (j == 0) {
				if (pImg[i + j - w] == 0) tempImage[i + j] = index++;
				else tempImage[i + j] = tempImage[i + j - w];
			}
			else if (i == 0) {
				if (pImg[i + j - 1] == 0) tempImage[i + j] = index++;
				else tempImage[i + j] = tempImage[i + j - 1];
			}
			else {
				if (pImg[i + j - 1] == 0 && pImg[i + j - w] == 0) {
					tempImage[i + j] = index++;
				}
				else if (pImg[i + j - 1] == 255 && pImg[i + j - w] == 255) {
					tempImage[i + j] = tempImage[i + j - 1];
					int leftLbl = tempImage[i + j - 1];
					int upLbl = tempImage[i + j - w];

					if (leftLbl != upLbl && !(left == leftLbl && up == upLbl)) {
						Lmax = (leftLbl > upLbl) ? leftLbl : upLbl;
						Lmin = (leftLbl < upLbl) ? leftLbl : upLbl;

						while (LK[Lmax] != Lmax) { Lmax = LK[Lmax]; }
						while (LK[Lmin] != Lmin) { Lmin = LK[Lmin]; }

						if (Lmax > Lmin) LK[Lmax] = Lmin;
						else LK[Lmin] = Lmax;

						left = leftLbl;
						up = upLbl;
					}
				}
				else {
					if (pImg[i + j - 1] == 255) tempImage[i + j] = tempImage[i + j - 1];
					else tempImage[i + j] = tempImage[i + j - w];
				}
			}
		}
	}

	// 第二步：整理等价表
	for (int i = 1; i < index; i++)
	{
		if (LK[i] != LK[LK[i]]) {
			int temp = LK[i];
			while (LK[temp] != temp) {
				temp = LK[temp];
				LK[i] = temp;
			}
		}
	}

	// 第三步：连通区域重新编号
	int type = 1;
	for (int i = 1; i < index; i++) {
		if (i == LK[i]) LK[i] = type++;
		else LK[i] = LK[LK[i]];
	}

	// 第四步：统计各连通域并找出最大连通域（人脸）
	int* pixelSum = (int*)calloc(type, sizeof(int));
	int* dstTemp = new int[w * h];
	memset(dstTemp, 0, w * h * sizeof(int));

	for (int i = 0; i < h * w; i += w) {
		for (int j = 0; j < w; j++) {
			if (tempImage[i + j] != 0) {
				int mappedLabel = LK[tempImage[i + j]];
				if (mappedLabel > 0 && mappedLabel < type) {
					dstTemp[i + j] = mappedLabel;
					pixelSum[mappedLabel]++;
				}
			}
		}
	}

	int maxIdx = 1;
	for (int i = 1; i < type; i++) {
		if (pixelSum[i] > pixelSum[maxIdx]) {
			maxIdx = i;
		}
	}

	int minX = w, maxX = 0, minY = h, maxY = 0;
	bool foundValidFace = false;

	for (int i = 0; i < h * w; i += w) {
		for (int j = 0; j < w; j++) {
			if (dstTemp[i + j] == maxIdx && pixelSum[maxIdx] > 50) {
				pImg[i + j] = 255;
				foundValidFace = true;
				if (j < minX) minX = j;
				if (j > maxX) maxX = j;
				if (i / w < minY) minY = i / w;
				if (i / w > maxY) maxY = i / w;
			}
			else {
				pImg[i + j] = 0;
			}
		}
	}

	if (foundValidFace && (maxX - minX > 5) && (maxY - minY > 5)) {
		// 严格按照 aRect 结构定义赋值（left, top, width, height）并在低分辨率下计算
		faceRect.left = minX;
		faceRect.top = minY;
		faceRect.width = maxX - minX;
		faceRect.height = maxY - minY;
		bFound = true;
	}
	else {
		bFound = false;
	}

	delete[] tempImage;
	delete[] dstTemp;
	free(pixelSum);
}


/****************************************************************************************/
/*         人脸区域定位与显示处理函数                 */
/****************************************************************************************/
DLL_EXP void faceLocAndDis(aBYTE* src, aRect* face, int w, int h, BYTE* pBuffer)
{
	int left = 0, top = 0, width = 0, height = 0;
	int flag = 0;
	int i, j;

	// 1. 扫描寻找顶部 (top) 与高度 (height)
	for (i = 0; i < w * h; i += w)
	{
		for (j = 0; j < w; j++)
		{
			if (src[i + j] == 255)
			{
				if (flag == 0)
				{
					top = i / w;
					flag = 1;
				}
				break;
			}
		}
		if ((j == w && flag == 1) || (i == (w * (h - 1))))
		{
			height = i / w - top;
			break;
		}
	}

	// 2. 扫描寻找左边界 (left) 和宽度 (width)
	flag = 0;
	for (i = 0; i < w; i++)
	{
		for (j = 0; j < w * h; j += w)
		{
			if (src[i + j] == 255)
			{
				if (flag == 0)
				{
					left = i;
					flag = 1;
				}
				break;
			}
		}
		if ((j == w * h && flag == 1) || (i == w - 1))
		{
			width = i - left;
			break;
		}
	}

	

	BUF_STRUCT* pBufStruct = (BUF_STRUCT*)pBuffer;

	// 3. 目标区域边界信息存到缓冲区，左边界、宽度、像素总数放大 1 倍
	pBufStruct->rcnFace.left = left * 2;
	pBufStruct->rcnFace.top = top;
	pBufStruct->rcnFace.width = width * 2;
	pBufStruct->rcnFace.height = height;
	pBufStruct->nFacePixelNum = width * height * 2;

	// 4. 将二值化图片扩展并复制到降采样彩色图片缓冲区中
	for (i = 0; i < w * h; i += w)
	{
		for (j = 0; j < w; j++)
		{
			pBufStruct->clrBmp_1d8[(i + j) * 2] = src[i + j];
			pBufStruct->clrBmp_1d8[(i + j) * 2 + 1] = src[i + j];
		}
	}

	// 5. 在视频中标记出人脸位置并适配最终显示坐标
	face->left = pBufStruct->rcnFace.left * 2;
	face->width = pBufStruct->rcnFace.width * 2;
	face->top = pBufStruct->rcnFace.top * 4;
	face->height = pBufStruct->rcnFace.height * 4;
}



/****************************************************************************************/
/*                             人脸检测与定位                                           */
/****************************************************************************************/


DLL_EXP void ON_PLUGINRUN(int w,int h,BYTE* pYBits,BYTE* pUBits,BYTE* pVBits,BYTE* pBuffer)
{
//pYBits 大小为w*h
//pUBits 和 pVBits 的大小为 w*h/2
//pBuffer 的大小为 w*h*4
//下面算法都基于一个假设，即w是16的倍数

	AFX_MANAGE_STATE(AfxGetStaticModuleState());//模块状态切换
	
      //请编写相应处理程序
	BUF_STRUCT* pBufStruct = (BUF_STRUCT*)pBuffer;
	if (pBufStruct->bNotInited) return;

	// Y 分量尺寸
	int w_1d8 = w / 2;
	int h_1d8 = h / 4;
	int size_1d8 = w_1d8 * h_1d8;

	// U、V 分量尺寸
	int skinW = w / 4;
	int skinH = h / 4;
	int skinSize = skinW * skinH;

	// 获取 Y、U、V 分量指针
	aBYTE* pY_1d8 = pBufStruct->clrBmp_1d8;
	aBYTE* pU_1d8 = pBufStruct->clrBmp_1d8 + size_1d8;
	aBYTE* pV_1d8 = pU_1d8 + skinSize;

	// 动态内存
	aBYTE* tempImage = myHeapAlloc(w * h / 16);
	aBYTE* tempImage1 = myHeapAlloc(w * h / 16);
	aBYTE* tempImage2 = myHeapAlloc(w * h / 16);

	// ==========================================
	// 步骤一：肤色建模与查表二值化
	// ==========================================
	
	// 根据 U、V 分量进行肤色建模
	for (int i = 0; i < skinSize; i++)
	{
		BYTE uVal = pU_1d8[i];
		BYTE vVal = pV_1d8[i];

		if (pBufStruct->pOtherVars->byHistMap_U[uVal] &&
			pBufStruct->pOtherVars->byHistMap_V[vVal])
		{
			tempImage[i] = 255;
		}
		else
		{
			tempImage[i] = 0;
		}
	}

	// 显示肤色建模结果
	if (bLastPlugin)
	{
		CopyToRect(tempImage, pYBits,
			skinW, skinH,
			w, h,
			w - skinW, h - skinH,
			true);
	}


	// ==========================================
	// 步骤二：形态学处理（开运算 + 闭运算优化）
	// ==========================================
	// 1. 3×3 开运算（先腐蚀后膨胀）
	CustomOpen(tempImage, tempImage1, tempImage2, skinW, skinH, 3);

	// 2. 7×7 闭运算（先膨胀后腐蚀）
	CustomClose(tempImage, tempImage1, tempImage2, skinW, skinH, 7);

	
	// 显示形态学处理结果

	if (bLastPlugin)
	{
		CopyToRect(
			tempImage, pYBits,             
			skinW, skinH,              
			w, h,                  
			0, 0,                  
			true);
	}

	
	// ==========================================
	// 步骤三：连通域标记与特征边界扫描
	// ==========================================
	
	aRect faceRect1d8 = { 0 };
	bool bFaceFound = false;
	ConnectedComponentLabeling(tempImage, skinW, skinH, faceRect1d8, bFaceFound);


	// ==========================================
	// 步骤四：人脸区域定位及显示
	// ==========================================

	aRect finalFaceRect;
	//调用定位函数计算最终显示坐标
	faceLocAndDis(tempImage, &finalFaceRect, skinW, skinH, pBuffer);
		
	// 画人脸矩形框
	if (bLastPlugin)
	{
		DrawRectangle(pYBits, w, h, finalFaceRect, TYUV1(226, 0, 149), false);
	}
	

	// 设置当前显示图像指针
	pBufStruct->displayImage = pYBits;

	myHeapFree(tempImage2);
	myHeapFree(tempImage1);
	myHeapFree(tempImage);
}


DLL_EXP void ON_PLUGINEXIT()
{
	AFX_MANAGE_STATE(AfxGetStaticModuleState());//模块状态切换
	//theApp.dlg.DestroyWindow();
}

