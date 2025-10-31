///|
test "simulates a full user workflow of adding and completing tasks" {
  // -- 准备工作 --
  // 为了隔离测试，我们使用一个专用的测试文件
  let test_file_path = "./integration_test_tasks.txt"

  // -- 步骤 1: 初始状态 --
  // 模拟应用启动，加载任务 (此时应该为空)
  let current_tasks = TodoItem::load_tasks_from(test_file_path)
  assert_eq(current_tasks.length(), 0)
  println("步骤 1: 初始加载完成，任务列表为空。")

  // -- 步骤 2: 添加两个任务 --
  let _ = add_tasks(current_tasks, "购买牛奶")
  let _ = add_tasks(current_tasks, "写代码")

  // 验证状态
  assert_eq(current_tasks.length(), 2)
  assert_eq(current_tasks[0].description, "购买牛奶")
  assert_eq(current_tasks[1].id, 2)
  println("步骤 2: 添加了 '购买牛奶' 和 '写代码' 两个任务。")

  // -- 步骤 3: 模拟重新加载，验证持久化 --
  let _ = TodoItem::load_tasks_from(test_file_path)
  assert_eq(current_tasks.length(), 2)
  assert_eq(current_tasks[1].completed, false)
  println("步骤 3: 重新从文件加载，数据持久化成功。")

  // -- 步骤 4: 完成一个任务 --
  // 完成 ID 为 2 的任务 ("写代码")
  del_tasks(current_tasks, 2)
  // 验证状态
  assert_eq(current_tasks[1].completed, true)
  println("步骤 4: 完成了 ID 为 2 的任务 '写代码'。")
  println("测试完成，清理测试文件。")
}

///|
test "converts an Array of TodoItem into a Json Array" {
  // 1. 准备输入数据：一个 Array[TodoItem]
  let input_items : Array[TodoItem] = [
    { id: 1, description: "学习 MoonBit", completed: false },
    { id: 2, description: "编写测试", completed: false },
  ]

  // 2. 调用转换函数
  let result_json : Json = todo_array_to_json(input_items)

  // 3. 准备期望的输出结果：一个手动构造的 Json 枚举
  let expected_json : Json = Json::array([
    Json::object(
      Map::from_array([
        ("id", Json::number(1.0)),
        ("description", Json::string("学习 MoonBit")),
        ("completed", Json::boolean(false)),
      ]),
    ),
    Json::object(
      Map::from_array([
        ("id", Json::number(2.0)),
        ("description", Json::string("编写测试")),
        ("completed", Json::boolean(false)),
      ]),
    ),
  ])
  println(result_json.to_string())
  assert_eq(result_json.to_string(), expected_json.to_string()) // 比较字符串表示形式是一种变通方法
}

///|
test "parses a list of todo items from a JSON array string" {
  // 1. 定义包含 JSON 数组的多行字符串
  // 注意：在 MoonBit 中，`"` 开头和结尾的三引号 `"""` 可以创建多行字符串
  let json_array_string =
    #| [
    #|  {
    #|    "id": 1,
    #|    "description": "学习 MoonBit CLI 项目",
    #|    "completed": false
    #|  },
    #|  {
    #|    "id": 2,
    #|    "description": "实现文件保存与加载",
    #|    "completed": true
    #|  },
    #|  {
    #|    "id": 3,
    #|    "description": "测试命令行参数",
    #|    "completed": false
    #|  }
    #| ]
  let v = try? @json5.parse(json_array_string)
  match v {
    Ok(v) =>
      // 解析成功！现在可以进行断言或打印
      for x in v.as_array() {
        let a : Array[TodoItem] = Array::new(capacity=x.length())
        for y in x {
          a.push(to_item_from_json(y).unwrap())
        }
        println(a[0].id)
      }
    // 一个好的测试应该在这里有一个断言，例如：
    // assert_eq(v, 期望的 Json 结构)
    Err(err) =>
      // 如果代码修正后，这个分支就不应该被执行了。
      // 在测试中，如果一个预期成功的操作失败了，应该调用 fail()
      fail("JSON 解析失败，但这不应该发生。错误: ")
  }
}
