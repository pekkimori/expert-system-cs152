"""Responsive Tkinter front end for the Buenos Aires expert system."""

from contextlib import redirect_stdout
from queue import Empty, Queue
from threading import Event, Thread
import tkinter as tk
from tkinter import scrolledtext, ttk

from ba_expert_system import LABELS, run


class EventOutput:
    def __init__(self, events):
        self.events = events

    def write(self, text):
        if text:
            self.events.put(("output", text))
        return len(text)

    def flush(self):
        pass


class ExpertSystemApp:
    def __init__(self, root):
        self.root = root
        self.root.title("Buenos Aires Expert System")
        self.root.minsize(620, 560)
        self.events = Queue()
        self.form_vars = []

        container = ttk.Frame(root, padding=16)
        container.pack(fill="both", expand=True)
        ttk.Label(container, text="Explore Buenos Aires", style="Title.TLabel").pack(anchor="w")
        ttk.Label(
            container,
            text="Answer a few relevant questions to find places that fit your plans.",
            wraplength=760,
        ).pack(anchor="w", pady=(4, 12))

        self.output = scrolledtext.ScrolledText(container, height=13, wrap="word", state="disabled")
        self.output.pack(fill="both", expand=True)
        self.form = ttk.Frame(container)
        self.form.pack(fill="x", pady=(12, 0))
        self.start_button = ttk.Button(self.form, text="Start consultation", command=self.start)
        self.start_button.pack(anchor="w")
        self.root.after(50, self.process_events)

    def start(self):
        self.start_button.configure(state="disabled")
        self.clear_form()
        self.append_output("\nStarting a new consultation.\n")
        Thread(target=self.consult, daemon=True).start()

    def consult(self):
        output = EventOutput(self.events)

        def request(kind, prompt, choices=None, multiple=False):
            completed = Event()
            message = {
                "kind": kind,
                "prompt": prompt,
                "choices": choices,
                "multiple": multiple,
                "completed": completed,
            }
            self.events.put(("question", message))
            completed.wait()
            return message["answer"]

        try:
            with redirect_stdout(output):
                run(
                    read=lambda prompt: request("input", prompt),
                    select=lambda prompt, choices, multiple: request(
                        "select", prompt, choices, multiple
                    ),
                )
        except Exception as error:
            self.events.put(("error", str(error)))
        else:
            self.events.put(("done", None))

    def process_events(self):
        while True:
            try:
                kind, payload = self.events.get_nowait()
            except Empty:
                break
            if kind == "output":
                self.append_output(payload)
            elif kind == "question":
                self.show_question(payload)
            elif kind == "error":
                self.append_output(f"\nConsultation failed: {payload}\n")
                self.finish()
            elif kind == "done":
                self.finish()
        self.root.after(50, self.process_events)

    def append_output(self, text):
        self.output.configure(state="normal")
        self.output.insert("end", text)
        self.output.see("end")
        self.output.configure(state="disabled")

    def clear_form(self):
        for child in self.form.winfo_children():
            child.destroy()

    def show_question(self, message):
        self.clear_form()
        ttk.Label(
            self.form, text=message["prompt"], wraplength=760, justify="left"
        ).pack(anchor="w", pady=(0, 8))

        if message["kind"] == "input":
            entry = ttk.Entry(self.form)
            entry.pack(fill="x", pady=(0, 8))
            entry.focus_set()
            submit = lambda: self.submit(message, entry.get())
            entry.bind("<Return>", lambda _: submit())
            ttk.Button(self.form, text="Continue", command=submit).pack(anchor="e")
            return

        choices = message["choices"]
        if message["multiple"]:
            for choice in choices:
                variable = tk.BooleanVar(value=False)
                self.form_vars.append((choice, variable))
                ttk.Checkbutton(
                    self.form, text=LABELS.get(choice, choice.capitalize()), variable=variable
                ).pack(anchor="w")
        else:
            variable = tk.StringVar(value="")
            self.form_vars = variable
            for choice in choices:
                ttk.Radiobutton(
                    self.form,
                    text=LABELS.get(choice, choice.capitalize()),
                    value=choice,
                    variable=variable,
                ).pack(anchor="w")

        def submit_selection():
            if message["multiple"]:
                answer = [choice for choice, selected in self.form_vars if selected.get()]
            else:
                answer = self.form_vars.get()
                if not answer:
                    return
            self.submit(message, answer)

        ttk.Button(self.form, text="Continue", command=submit_selection).pack(
            anchor="e", pady=(8, 0)
        )

    def submit(self, message, answer):
        message["answer"] = answer
        self.form_vars = []
        message["completed"].set()
        self.clear_form()
        ttk.Label(self.form, text="One moment…").pack(anchor="w")

    def finish(self):
        self.clear_form()
        self.start_button = ttk.Button(
            self.form, text="Start another consultation", command=self.start
        )
        self.start_button.pack(anchor="w")


def main():
    root = tk.Tk()
    ttk.Style(root).configure("Title.TLabel", font=("TkDefaultFont", 18, "bold"))
    ExpertSystemApp(root)
    root.mainloop()


if __name__ == "__main__":
    main()
