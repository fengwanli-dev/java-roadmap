# 阶段一接口规范（12/13 验收用）

> 这 8 个接口就是 12/13 的验收标准。「全通」的定义在文末的清单里。
> 数据库直接用 `w1_mysql/schema.sql` 建的 `seckill_demo`，别再另设计一套。

## 统一返回体

所有接口（包括出错）都返回这个结构，HTTP 状态码同时给对：

```json
{
  "code": 0,
  "message": "ok",
  "data": {}
}
```

- `code = 0` 表示成功，非 0 表示业务失败
- 出错时 HTTP 状态码用 4xx/5xx，不要一律 200
- `data` 在失败时给 `null`

## 错误码

| code | HTTP | 含义 |
| --- | --- | --- |
| 0 | 200 | 成功 |
| 40001 | 400 | 参数校验失败（`message` 里写清哪个字段） |
| 40401 | 404 | 资源不存在 |
| 40901 | 409 | 库存不足 / 重复提交 |
| 50001 | 500 | 服务端异常（不要暴露堆栈给前端） |

## 接口清单

| # | 方法 | 路径 | 说明 |
| --- | --- | --- | --- |
| 1 | POST | `/api/tickets` | 新增票 |
| 2 | GET | `/api/tickets/{id}` | 票详情 |
| 3 | GET | `/api/tickets` | 分页 + 条件查询 |
| 4 | PUT | `/api/tickets/{id}` | 修改票 |
| 5 | DELETE | `/api/tickets/{id}` | 下架（软删除，改 status=0） |
| 6 | POST | `/api/orders` | 下单（扣库存） |
| 7 | GET | `/api/orders/{id}` | 订单详情 |
| 8 | GET | `/api/orders` | 某用户订单分页 |

### 1. POST /api/tickets

请求：

```json
{ "title": "跨年演唱会·内场", "price": 688.00, "stock": 50, "startTime": "2026-12-31 20:00:00" }
```

校验：`title` 非空且 ≤64 字；`price` > 0；`stock` ≥ 0；`startTime` 格式正确且是未来时间。

响应：`{"code":0,"data":{"id":7}}`

### 2. GET /api/tickets/{id}

响应 `data`：`id, title, price, stock, status, startTime`
不存在返回 `40401`。

### 3. GET /api/tickets

参数：`page`（默认 1）、`size`（默认 10，最大 100）、`keyword`（可选，按 title 模糊）、`status`（可选）。
排序：`price` 升序。

响应 `data`：

```json
{ "total": 57, "page": 1, "size": 10, "list": [ { "id": 6, "title": "校园音乐节·早鸟", "price": 66.00 } ] }
```

### 4. PUT /api/tickets/{id}

只允许改 `title` / `price` / `stock` / `startTime`，不允许改 `id`。
库存改成比已售还少时返回 `40001`。

### 5. DELETE /api/tickets/{id}

软删除：`status = 0`。重复删除返回成功（幂等）。

### 6. POST /api/orders

请求：

```json
{ "userId": 1, "ticketId": 2, "quantity": 2 }
```

规则：

- `quantity` ≥ 1 且 ≤ 5
- 库存不足返回 `40901`，**库存不能被扣成负数**
- 成功时 `amount = price × quantity`，`status = 0`（待支付）

响应：`{"code":0,"data":{"orderId":13,"amount":176.00}}`

**这个接口就是后面做秒杀的原点。** 现在怎么写都不许加锁、不许用 Redis，先让它在并发下出错——12/25 压测要复现的就是这个错。

### 7. GET /api/orders/{id}

`data` 里带上票名（联表查），不要只给 `ticketId`。

### 8. GET /api/orders

参数：`userId` 必填，`page`、`size`、`status` 可选。
按 `created_at` 倒序。

## 12/13 验收清单

「全通」= 下面每一条都打勾：

- [ ] 8 个接口全部能用 Postman 调通，存成一个 Collection，能一键跑
- [ ] 参数校验生效：故意传 `price = -1`、`quantity = 0`，返回 `40001` 且 `message` 说清哪个字段
- [ ] 查不存在的 id 返回 `40401`，不是 500，也不是空对象
- [ ] 下单成功后，`ticket.stock` 确实减少，`orders` 里有一条记录，金额算对
- [ ] 库存为 0 时下单返回 `40901`
- [ ] 分页接口 `total` 和 `list.size()` 都对，`page=9999` 返回空列表而不是报错
- [ ] Knife4j 打开能看见全部 8 个接口和参数说明
- [ ] 全局异常处理器生效：随便抛个 `RuntimeException`，返回标准返回体而不是 Whitelabel 页面
- [ ] 日志里每个请求有 `traceId`，能按 id 串起一次请求
- [ ] 代码分层清楚：Controller 不写 SQL，Service 不碰 `HttpServletRequest`

## 面试时怎么讲这一段

> 「阶段一我做了一个票务管理的 CRUD 服务，8 个接口，用 Spring Boot 3 + MyBatis-Plus，
> 统一返回体和全局异常处理，参数校验用 `@Valid`，
> 下单扣库存这一步我**故意**先写成没有并发控制的版本，后面压测就是为了复现超卖。」

前半句证明你会写工程，后半句证明你懂为什么下一阶段要动并发。**建议就是从这里来的。**
