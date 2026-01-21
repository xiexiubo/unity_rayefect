using UnityEngine;

public class RayLengthController : MonoBehaviour
{
    public Transform objectA;          // A物体
    public Transform objectDir;          // A物体
    public Transform objectB;          // B射线物体
    public Transform objectC;          // C目标物体
    public GameObject effectD;         // D特效
    public float defaultLength = 20f;  // 默认射线长度

    private LineRenderer lineRenderer;
    private float currentLength;
    private bool isColliding = false;

    private void Start()
    {
        // 获取LineRenderer组件
        lineRenderer = objectB.GetComponent<LineRenderer>();
        if (lineRenderer == null)
        {
            lineRenderer = objectB.gameObject.AddComponent<LineRenderer>();
            // 设置LineRenderer属性
            lineRenderer.startWidth = 01f;
            lineRenderer.endWidth = 01f;
            lineRenderer.positionCount = 2;
            lineRenderer.material = new Material(Shader.Find("Sprites/Default"));
            lineRenderer.startColor = Color.red;
            lineRenderer.endColor = Color.red;
            lineRenderer.widthMultiplier = 0.0061f;
            currentLength = defaultLength;
        }

       
    }

    private void Update()
    {
        // 确保所有必要的引用都存在
        if (objectA == null || objectB == null || objectC == null|| objectDir == null)
        {
            Debug.LogError("Missing required object references!");
            return;
        }

        objectA.transform.LookAt(objectDir.transform.position);
        // 将B物体绑定到A物体
        //objectB.position = objectA.position;
        //objectBrotation = objectArotation;
        // 进行射线检测
        RaycastHit hit;
        Vector3 rayDirection = objectA.forward;
        bool hitDetected = Physics.Raycast(objectA.position, rayDirection, out hit, defaultLength);

        // 检查是否命中了C物体
        bool hitObjectC = hitDetected && hit.collider != null;//&& hit.collider.gameObject == objectC.gameObject;

        if (hitObjectC)
        {
            // 命中C物体，调整射线长度
            currentLength = hit.distance;
            isColliding = true;

            // 在碰撞点播放D特效
            if (effectD != null)
            {
               
                effectD.transform.position = hit.point;
                effectD.SetActive(true);
            }
        }
        else if (isColliding)
        {
            // 之前在碰撞，现在没有碰撞了，恢复默认长度
            currentLength = defaultLength;
            isColliding = false;
            effectD.SetActive(false);
        }

        // 更新射线的位置
        UpdateRayPosition();
    }

    private void UpdateRayPosition()
    {
        // 设置射线的两个端点
        Vector3 startPoint = objectA.position;
        Vector3 endPoint = objectA.position + objectA.forward * currentLength;

        lineRenderer.SetPosition(0, startPoint);
        lineRenderer.SetPosition(1, endPoint);
    }

    // 可视化射线检测
    private void OnDrawGizmos()
    {
        if (objectA != null && objectB != null)
        {
            Gizmos.color = Color.green;
            Gizmos.DrawRay(objectA.position, objectA.forward * defaultLength);
        }
    }
}