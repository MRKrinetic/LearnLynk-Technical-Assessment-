import { supabase } from "../../../lib/supabaseClient";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";

type Task = {
  id: string;
  type: string;
  status: string;
  application_id: string;
  due_at: string;
};

export default function TodayDashboard() {
  const queryClient = useQueryClient();

  async function fetchTasks(): Promise<Task[]> {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const tomorrow = new Date(today);
    tomorrow.setDate(today.getDate() + 1);

    const { data, error } = await supabase
      .from("tasks")
      .select("*")
      .eq("status", "open")
      .gte("due_at", today.toISOString())
      .lt("due_at", tomorrow.toISOString());

    if (error) throw error;
    return data ?? [];
  }

  const {
    data: tasks = [],
    isLoading,
    isError,
  } = useQuery({
    queryKey: ["todayTasks"],
    queryFn: fetchTasks,
  });

  const markComplete = useMutation({
    mutationFn: async (taskId: string) => {
      const { error } = await supabase
        .from("tasks")
        .update({ status: "completed" })
        .eq("id", taskId);

      if (error) throw error;
    },
    onSuccess: () => {
      queryClient.invalidateQueries(["todayTasks"]);
    },
  });

  if (isLoading) return <div>Loading tasks...</div>;
  if (isError) return <div style={{ color: "red" }}>Failed to load tasks</div>;

  return (
    <main style={{ padding: "1.5rem" }}>
      <h1>Today&apos;s Tasks</h1>

      {tasks.length === 0 && <p>No tasks due today 🎉</p>}

      {tasks.length > 0 && (
        <table>
          <thead>
            <tr>
              <th>Type</th>
              <th>Application</th>
              <th>Due At</th>
              <th>Status</th>
              <th>Action</th>
            </tr>
          </thead>
          <tbody>
            {tasks.map((t) => (
              <tr key={t.id}>
                <td>{t.type}</td>
                <td>{t.application_id}</td>
                <td>{new Date(t.due_at).toLocaleString()}</td>
                <td>{t.status}</td>
                <td>
                  {t.status !== "completed" && (
                    <button
                      onClick={() => markComplete.mutate(t.id)}
                      disabled={markComplete.isLoading}
                    >
                      {markComplete.isLoading
                        ? "Updating..."
                        : "Mark Complete"}
                    </button>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </main>
  );
}
